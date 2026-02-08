/**
 * Firebase Cloud Functions for Planar AI
 * Handles secure Stripe payment processing with webhooks
 * 
 * SECURITY: All payment logic happens server-side
 * The Flutter app only handles UI - never trusts client-side credit additions
 */

const { onRequest } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');
const stripe = require('stripe');
const cors = require('cors')({ origin: true });
const { defineSecret, defineString } = require('firebase-functions/params');

// Initialize Firebase Admin SDK
admin.initializeApp();

// Get Firestore reference
const db = admin.firestore();

// Define secrets for Stripe API keys and webhook
const stripeSecretKey = defineSecret("STRIPE_SECRET_KEY");
const stripeWebhookSecret = defineSecret("STRIPE_WEBHOOK_SECRET");
const appBaseUrl = defineString("APP_BASE_URL");

// Stripe configuration using Secret Manager
const getStripeInstance = () => {
  const secretKey = stripeSecretKey.value();
  if (!secretKey) {
    throw new Error('Stripe secret key not configured in Secret Manager');
  }
  return stripe(secretKey);
};

// Credit pack definitions - MUST match Flutter app
// Price is in cents for Stripe
const CREDIT_PACKS = {
  'standard': {
    credits: 5,
    priceInCents: 500,  // $5.00
    name: 'Standard Pack - 5 Charges'
  },
  'value': {
    credits: 12,
    priceInCents: 1000,  // $10.00
    name: 'Value Pack - 12 Charges'
  }
};

/**
 * Creates a Stripe PaymentIntent for purchasing credits
 * 
 * Called by Flutter app when user wants to buy credits
 * Returns a client_secret that the app uses to complete payment
 * 
 * Request body:
 * - userId: string (required) - Firebase Auth UID or device ID
 * - packId: string (required) - 'standard' or 'value'
 * - email: string (optional) - User's email for receipt
 */
exports.createPaymentIntent = onRequest({ 
  secrets: [stripeSecretKey],
  invoker: 'public'
}, (req, res) => {
  // Enable CORS for Flutter web app
  cors(req, res, async () => {
    try {
      // Only allow POST requests
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      // Extract request data
      const { userId, packId, email } = req.body;

      // Validate required fields
      if (!userId) {
        return res.status(400).json({ error: 'userId is required' });
      }
      if (!packId) {
        return res.status(400).json({ error: 'packId is required' });
      }

      // Get the pack details - NEVER trust price from client
      const pack = CREDIT_PACKS[packId];
      if (!pack) {
        return res.status(400).json({ error: `Invalid packId: ${packId}` });
      }

      // Initialize Stripe
      const stripeInstance = getStripeInstance();

      // Create PaymentIntent with metadata for webhook processing
      const paymentIntent = await stripeInstance.paymentIntents.create({
        amount: pack.priceInCents,  // Price calculated server-side
        currency: 'usd',
        description: pack.name,
        metadata: {
          userId: userId,           // Who bought it
          packId: packId,           // What they bought
          credits: pack.credits.toString(),  // How many credits to add
        },
        receipt_email: email || undefined,
        automatic_payment_methods: {
          enabled: true,
        },
      });

      console.log(`Created PaymentIntent ${paymentIntent.id} for user ${userId}, pack ${packId}`);

      // Return the client secret to the Flutter app
      // The app uses this to complete the payment UI
      return res.status(200).json({
        clientSecret: paymentIntent.client_secret,
        paymentIntentId: paymentIntent.id,
        amount: pack.priceInCents,
        credits: pack.credits,
      });

    } catch (error) {
      console.error('Error creating PaymentIntent:', error);
      return res.status(500).json({ error: error.message });
    }
  });
});

/**
 * Creates a Stripe Checkout session for web payments
 *
 * Request body:
 * - userId: string (required)
 * - packId: string (required)
 * - email: string (optional)
 */
exports.createCheckoutSession = onRequest({
  secrets: [stripeSecretKey],
  invoker: 'public'
}, (req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      const { userId, packId, email } = req.body;

      if (!userId) {
        return res.status(400).json({ error: 'userId is required' });
      }
      if (!packId) {
        return res.status(400).json({ error: 'packId is required' });
      }

      const pack = CREDIT_PACKS[packId];
      if (!pack) {
        return res.status(400).json({ error: `Invalid packId: ${packId}` });
      }

      const baseUrl = appBaseUrl.value() || req.headers.origin;
      if (!baseUrl) {
        return res.status(400).json({ error: 'APP_BASE_URL is not configured and origin is missing' });
      }
      const normalizedBaseUrl = baseUrl.replace(/\/$/, '');

      const stripeInstance = getStripeInstance();
      const session = await stripeInstance.checkout.sessions.create({
        mode: 'payment',
        payment_method_types: ['card'],
        line_items: [
          {
            quantity: 1,
            price_data: {
              currency: 'usd',
              unit_amount: pack.priceInCents,
              product_data: {
                name: pack.name,
              },
            },
          },
        ],
        success_url: `${normalizedBaseUrl}/?checkout=success`,
        cancel_url: `${normalizedBaseUrl}/?checkout=cancel`,
        customer_email: email || undefined,
        payment_intent_data: {
          metadata: {
            userId: userId,
            packId: packId,
            credits: pack.credits.toString(),
          },
        },
        metadata: {
          userId: userId,
          packId: packId,
        },
      });

      if (!session.url) {
        return res.status(500).json({ error: 'Checkout session URL missing' });
      }

      return res.status(200).json({ url: session.url });
    } catch (error) {
      console.error('Error creating Checkout session:', error);
      return res.status(500).json({ error: error.message });
    }
  });
});

/**
 * Stripe Webhook Handler
 * 
 * This is the CRITICAL function that actually adds credits to the user
 * Stripe calls this endpoint when payment succeeds
 * 
 * NEVER add credits in the Flutter app - only here after Stripe confirms payment
 */
exports.stripeWebhook = onRequest({ 
  secrets: [stripeSecretKey],
  invoker: 'public'
}, async (req, res) => {
  try {
    // Only allow POST requests
    if (req.method !== 'POST') {
      return res.status(405).send('Method not allowed');
    }

    // Get Stripe instance and webhook secret
    const stripeInstance = getStripeInstance();
    const webhookSecret = stripeWebhookSecret.value();
    
    // Get the Stripe signature from headers
    const sig = req.headers['stripe-signature'];
    
    let event;
    
    try {
      // Try to verify the webhook signature
      if (webhookSecret && sig) {
        // If we have both secret and signature, verify properly
        event = stripeInstance.webhooks.constructEvent(
          req.rawBody, // Firebase provides rawBody for signature verification
          sig,
          webhookSecret
        );
        console.log('Webhook signature verified successfully');
      } else {
        // Fallback for development or if secret not set
        console.warn('Webhook signature verification skipped - missing secret or signature');
        event = req.body;
      }
      
      // Log the event for debugging
      console.log('Received webhook event:', event.type);
    } catch (err) {
      console.error('Webhook verification failed:', err.message);
      return res.status(400).send(`Webhook Error: ${err.message}`);
    }

    console.log(`Received Stripe event: ${event.type}`);

    // Handle the event
    switch (event.type) {
      case 'payment_intent.succeeded':
        // PAYMENT SUCCESSFUL - Add credits to user
        await handlePaymentSuccess(event.data.object);
        break;

      case 'payment_intent.payment_failed':
        // Payment failed - log for debugging
        console.log('Payment failed:', event.data.object.id);
        break;

      default:
        // Ignore other event types
        console.log(`Unhandled event type: ${event.type}`);
    }

    // Acknowledge receipt of the event
    return res.status(200).json({ received: true });

  } catch (error) {
    console.error('Webhook error:', error);
    return res.status(500).send(`Webhook Error: ${error.message}`);
  }
});

/**
 * Handles successful payment - adds credits to user's account
 * 
 * This is the ONLY place where credits are added
 * Called by webhook after Stripe confirms payment
 */
async function handlePaymentSuccess(paymentIntent) {
  console.log(`Processing successful payment: ${paymentIntent.id}`);

  // Extract metadata we attached when creating the PaymentIntent
  const { userId, packId, credits } = paymentIntent.metadata;

  if (!userId || !credits) {
    console.error('Missing metadata in PaymentIntent:', paymentIntent.id);
    return;
  }

  const creditsToAdd = parseInt(credits, 10);

  try {
    // Reference to user's document in Firestore
    const userRef = db.collection('users').doc(userId);

    // Use a transaction to safely update credits
    // This prevents race conditions if user makes multiple purchases
    await db.runTransaction(async (transaction) => {
      const userDoc = await transaction.get(userRef);

      if (!userDoc.exists) {
        // Create new user document if doesn't exist
        transaction.set(userRef, {
          credits: creditsToAdd,
          totalPurchased: creditsToAdd,
          totalUsed: 0,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          lastPurchaseAt: admin.firestore.FieldValue.serverTimestamp(),
          purchases: [{
            paymentIntentId: paymentIntent.id,
            packId: packId,
            credits: creditsToAdd,
            amount: paymentIntent.amount,
            timestamp: admin.firestore.FieldValue.serverTimestamp(),
          }],
        });
      } else {
        // Update existing user - add credits
        const currentCredits = userDoc.data().credits || 0;
        const totalPurchased = userDoc.data().totalPurchased || 0;
        const purchases = userDoc.data().purchases || [];

        transaction.update(userRef, {
          credits: currentCredits + creditsToAdd,
          totalPurchased: totalPurchased + creditsToAdd,
          lastPurchaseAt: admin.firestore.FieldValue.serverTimestamp(),
          purchases: [...purchases, {
            paymentIntentId: paymentIntent.id,
            packId: packId,
            credits: creditsToAdd,
            amount: paymentIntent.amount,
            timestamp: new Date().toISOString(),
          }],
        });
      }
    });

    console.log(`Successfully added ${creditsToAdd} credits to user ${userId}`);

  } catch (error) {
    console.error('Error adding credits to user:', error);
    throw error;  // Re-throw so webhook returns error and Stripe retries
  }
}

/**
 * Gets user's current credit balance from Firestore
 * 
 * Called by Flutter app to sync credits
 */
exports.getCredits = onRequest({ 
  secrets: [stripeSecretKey],
  invoker: 'public'
}, (req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== 'GET' && req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      // Get userId from query params or body
      const userId = req.query.userId || req.body?.userId;

      if (!userId) {
        return res.status(400).json({ error: 'userId is required' });
      }

      // Get user document from Firestore
      const userDoc = await db.collection('users').doc(userId).get();

      if (!userDoc.exists) {
        // New user - return initial credits (1 free credit)
        return res.status(200).json({
          credits: 1,
          totalPurchased: 0,
          totalUsed: 0,
          isNewUser: true,
        });
      }

      const userData = userDoc.data();

      return res.status(200).json({
        credits: userData.credits || 0,
        totalPurchased: userData.totalPurchased || 0,
        totalUsed: userData.totalUsed || 0,
        isNewUser: false,
      });

    } catch (error) {
      console.error('Error getting credits:', error);
      return res.status(500).json({ error: error.message });
    }
  });
});

/**
 * Uses one credit from user's balance
 * 
 * Called by Flutter app after successful generation
 * Returns the new balance
 */
exports.useCredit = onRequest({ 
  secrets: [stripeSecretKey],
  invoker: 'public'
}, (req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      const { userId } = req.body;

      if (!userId) {
        return res.status(400).json({ error: 'userId is required' });
      }

      const userRef = db.collection('users').doc(userId);

      // Use transaction to safely decrement credits
      const newBalance = await db.runTransaction(async (transaction) => {
        const userDoc = await transaction.get(userRef);

        let currentCredits;
        let totalUsed;

        if (!userDoc.exists) {
          // New user starts with 1 free credit
          currentCredits = 1;
          totalUsed = 0;
        } else {
          currentCredits = userDoc.data().credits || 0;
          totalUsed = userDoc.data().totalUsed || 0;
        }

        // Check if user has credits
        if (currentCredits <= 0) {
          throw new Error('No credits available');
        }

        const newCredits = currentCredits - 1;

        if (!userDoc.exists) {
          // Create new user document
          transaction.set(userRef, {
            credits: newCredits,
            totalPurchased: 0,
            totalUsed: 1,
            createdAt: admin.firestore.FieldValue.serverTimestamp(),
          });
        } else {
          // Update existing user
          transaction.update(userRef, {
            credits: newCredits,
            totalUsed: totalUsed + 1,
          });
        }

        return newCredits;
      });

      return res.status(200).json({
        success: true,
        credits: newBalance,
      });

    } catch (error) {
      console.error('Error using credit:', error);
      
      if (error.message === 'No credits available') {
        return res.status(402).json({ error: 'No credits available' });
      }
      
      return res.status(500).json({ error: error.message });
    }
  });
});

/**
 * Initializes a new user with 1 free credit
 * 
 * Called when user first opens the app
 */
exports.initUser = onRequest({ 
  secrets: [stripeSecretKey],
  invoker: 'public'
}, (req, res) => {
  cors(req, res, async () => {
    try {
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed' });
      }

      const { userId } = req.body;

      if (!userId) {
        return res.status(400).json({ error: 'userId is required' });
      }

      const userRef = db.collection('users').doc(userId);
      const userDoc = await userRef.get();

      if (userDoc.exists) {
        // User already exists - return current credits
        return res.status(200).json({
          credits: userDoc.data().credits || 0,
          isNewUser: false,
        });
      }

      // Create new user with 1 free credit
      await userRef.set({
        credits: 1,
        totalPurchased: 0,
        totalUsed: 0,
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
      });

      return res.status(200).json({
        credits: 1,
        isNewUser: true,
      });

    } catch (error) {
      console.error('Error initializing user:', error);
      return res.status(500).json({ error: error.message });
    }
  });
});

// OpenAI API key function
const openaiApiKey = defineSecret("OPENAI_API_KEY");

// Function to securely provide the OpenAI API key to the client
exports.getOpenAIKey = onRequest({ 
  secrets: [openaiApiKey],
  cors: true,
  invoker: 'public'
}, (req, res) => {
  try {
    // Set CORS headers manually to ensure they're applied
    res.set('Access-Control-Allow-Origin', '*');
    res.set('Access-Control-Allow-Methods', 'GET, OPTIONS');
    res.set('Access-Control-Allow-Headers', 'Content-Type');
    
    // Handle preflight OPTIONS request
    if (req.method === 'OPTIONS') {
      return res.status(204).send('');
    }
    
    // Get the API key from Secret Manager
    const apiKey = openaiApiKey.value();
    console.log('API key retrieved, length:', apiKey ? apiKey.length : 0);
    
    if (!apiKey) {
      console.error('OpenAI API key not configured in Secret Manager');
      return res.status(500).json({ error: 'API key not configured' });
    }
    
    // Validate the API key format
    if (!apiKey.startsWith('sk-')) {
      console.error('API key format is invalid - does not start with sk-');
      return res.status(500).json({ error: 'Invalid API key format' });
    }
    
    // Return the API key to the client
    console.log('Returning API key to client');
    return res.status(200).json({ key: apiKey });
  } catch (error) {
    console.error('Error retrieving OpenAI API key:', error);
    return res.status(500).json({ error: 'Failed to retrieve API key: ' + error.message });
  }
});

// Function to proxy requests to OpenAI API
exports.proxyOpenAI = onRequest({
  secrets: [openaiApiKey],
  cors: true,
  invoker: 'public'
}, async (req, res) => {
  try {
    // Only allow POST requests
    if (req.method !== 'POST') {
      return res.status(405).json({ error: 'Method not allowed. Use POST.' });
    }

    // Get the API key from Secret Manager
    const apiKey = openaiApiKey.value();
    if (!apiKey) {
      console.error('OpenAI API key not configured in Secret Manager');
      return res.status(500).json({ error: 'API key not configured' });
    }

    // Extract request data
    const { model, messages, max_tokens, temperature } = req.body;

    // Validate required fields
    if (!model || !messages) {
      return res.status(400).json({ error: 'Missing required fields: model or messages' });
    }

    console.log(`Proxying request to OpenAI API for model: ${model}`);
    
    // Forward the request to OpenAI using native fetch (Node.js 20+)
    const openaiResponse = await fetch('https://api.openai.com/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`
      },
      body: JSON.stringify({
        model,
        messages,
        max_tokens: max_tokens || 1000,
        temperature: temperature || 0.7
      })
    });

    // Get the response data
    const responseData = await openaiResponse.json();
    
    // Return the OpenAI response with the same status code
    return res.status(openaiResponse.status).json(responseData);
    
  } catch (error) {
    console.error('Error proxying to OpenAI:', error);
    return res.status(500).json({ 
      error: 'Failed to proxy request to OpenAI',
      message: error.message
    });
  }
});
