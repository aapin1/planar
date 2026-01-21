# Lemon Squeezy Webhook Handler - Backend Reference

This document provides the backend implementation reference for handling Lemon Squeezy webhooks to manage subscription status in Planar AI.

## Overview

When a user completes a purchase through Lemon Squeezy, a webhook is sent to your backend. This webhook contains information about the subscription/order that you use to update the user's access in your database.

## Webhook Endpoint

```
POST /api/webhooks/lemonsqueezy
```

## Required Environment Variables

```env
LEMON_SQUEEZY_API_KEY=your_api_key
LEMON_SQUEEZY_WEBHOOK_SECRET=your_webhook_signing_secret
SUPABASE_URL=your_supabase_url
SUPABASE_SERVICE_KEY=your_supabase_service_role_key
```

## Webhook Events to Handle

1. **subscription_created** - New subscription started
2. **subscription_updated** - Subscription plan changed
3. **subscription_cancelled** - User cancelled (still active until period ends)
4. **subscription_expired** - Subscription period ended
5. **subscription_resumed** - Cancelled subscription resumed
6. **subscription_payment_success** - Recurring payment successful
7. **subscription_payment_failed** - Payment failed
8. **order_created** - One-time purchase (lifetime license)
9. **order_refunded** - Order was refunded

## Example Implementation (Node.js/Express)

```javascript
const express = require('express');
const crypto = require('crypto');
const { createClient } = require('@supabase/supabase-js');

const app = express();

// Supabase client with service role key
const supabase = createClient(
  process.env.SUPABASE_URL,
  process.env.SUPABASE_SERVICE_KEY
);

// Raw body parser for webhook signature verification
app.use('/api/webhooks/lemonsqueezy', express.raw({ type: 'application/json' }));

// Webhook handler
app.post('/api/webhooks/lemonsqueezy', async (req, res) => {
  try {
    // 1. Verify webhook signature
    const signature = req.headers['x-signature'];
    const payload = req.body.toString();
    
    const hash = crypto
      .createHmac('sha256', process.env.LEMON_SQUEEZY_WEBHOOK_SECRET)
      .update(payload)
      .digest('hex');
    
    if (hash !== signature) {
      console.error('Invalid webhook signature');
      return res.status(401).json({ error: 'Invalid signature' });
    }
    
    // 2. Parse the webhook payload
    const data = JSON.parse(payload);
    const eventName = data.meta.event_name;
    const attributes = data.data.attributes;
    
    // 3. Extract relevant data
    const email = attributes.user_email;
    const customerId = attributes.customer_id.toString();
    const variantId = attributes.variant_id.toString();
    const status = attributes.status;
    const renewsAt = attributes.renews_at;
    
    // 4. Determine subscription tier from variant ID
    const tier = getTierFromVariantId(variantId);
    
    // 5. Handle the event
    switch (eventName) {
      case 'subscription_created':
      case 'subscription_resumed':
      case 'subscription_payment_success':
        await activateSubscription({
          email,
          customerId,
          tier,
          expiresAt: renewsAt,
        });
        break;
        
      case 'subscription_cancelled':
        // Keep active until expiration
        await updateSubscriptionStatus({
          customerId,
          status: 'cancelled',
          expiresAt: renewsAt,
        });
        break;
        
      case 'subscription_expired':
      case 'subscription_payment_failed':
        await deactivateSubscription({ customerId });
        break;
        
      case 'order_created':
        // Lifetime license - no expiration
        if (tier === 'lifetime') {
          await activateSubscription({
            email,
            customerId,
            tier: 'lifetime',
            expiresAt: null, // Never expires
          });
        }
        break;
        
      case 'order_refunded':
        await deactivateSubscription({ customerId });
        break;
    }
    
    res.status(200).json({ received: true });
    
  } catch (error) {
    console.error('Webhook error:', error);
    res.status(500).json({ error: 'Webhook processing failed' });
  }
});

// Helper: Get tier from variant ID
function getTierFromVariantId(variantId) {
  const variantMap = {
    'YOUR_MONTHLY_VARIANT_ID': 'pro',
    'YOUR_YEARLY_VARIANT_ID': 'pro',
    'YOUR_LIFETIME_VARIANT_ID': 'lifetime',
  };
  return variantMap[variantId] || 'free';
}

// Helper: Activate subscription in database
async function activateSubscription({ email, customerId, tier, expiresAt }) {
  const { error } = await supabase
    .from('subscriptions')
    .upsert({
      email,
      customer_id: customerId,
      tier,
      is_active: true,
      expires_at: expiresAt,
      updated_at: new Date().toISOString(),
    }, {
      onConflict: 'email',
    });
    
  if (error) {
    console.error('Failed to activate subscription:', error);
    throw error;
  }
}

// Helper: Update subscription status
async function updateSubscriptionStatus({ customerId, status, expiresAt }) {
  const { error } = await supabase
    .from('subscriptions')
    .update({
      status,
      expires_at: expiresAt,
      updated_at: new Date().toISOString(),
    })
    .eq('customer_id', customerId);
    
  if (error) {
    console.error('Failed to update subscription:', error);
    throw error;
  }
}

// Helper: Deactivate subscription
async function deactivateSubscription({ customerId }) {
  const { error } = await supabase
    .from('subscriptions')
    .update({
      tier: 'free',
      is_active: false,
      updated_at: new Date().toISOString(),
    })
    .eq('customer_id', customerId);
    
  if (error) {
    console.error('Failed to deactivate subscription:', error);
    throw error;
  }
}

app.listen(3000, () => {
  console.log('Webhook server running on port 3000');
});
```

## Database Schema (Supabase/PostgreSQL)

```sql
-- Create subscriptions table
CREATE TABLE subscriptions (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  customer_id TEXT,
  tier TEXT DEFAULT 'free' CHECK (tier IN ('free', 'pro', 'lifetime')),
  is_active BOOLEAN DEFAULT false,
  status TEXT DEFAULT 'inactive',
  expires_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Create index for faster lookups
CREATE INDEX idx_subscriptions_email ON subscriptions(email);
CREATE INDEX idx_subscriptions_customer_id ON subscriptions(customer_id);

-- Enable Row Level Security
ALTER TABLE subscriptions ENABLE ROW LEVEL SECURITY;

-- Policy: Users can read their own subscription
CREATE POLICY "Users can read own subscription"
  ON subscriptions
  FOR SELECT
  USING (auth.email() = email);

-- Policy: Service role can manage all subscriptions
CREATE POLICY "Service role can manage subscriptions"
  ON subscriptions
  FOR ALL
  USING (auth.role() = 'service_role');
```

## API Endpoint for Client Verification

```javascript
// GET /api/subscription/status?email=user@example.com
app.get('/api/subscription/status', async (req, res) => {
  const { email } = req.query;
  
  if (!email) {
    return res.status(400).json({ error: 'Email required' });
  }
  
  const { data, error } = await supabase
    .from('subscriptions')
    .select('tier, is_active, expires_at')
    .eq('email', email)
    .single();
    
  if (error || !data) {
    return res.json({
      tier: 'free',
      isActive: false,
      expiresAt: null,
    });
  }
  
  // Check if subscription has expired
  const isExpired = data.expires_at && new Date(data.expires_at) < new Date();
  
  res.json({
    tier: isExpired ? 'free' : data.tier,
    isActive: !isExpired && data.is_active,
    expiresAt: data.expires_at,
  });
});
```

## Lemon Squeezy Dashboard Setup

1. Go to **Settings > Webhooks** in your Lemon Squeezy dashboard
2. Add a new webhook with your endpoint URL
3. Select the events you want to receive
4. Copy the signing secret to your environment variables
5. Test the webhook with the "Send test" button

## Security Considerations

1. **Always verify webhook signatures** - Never trust unverified webhooks
2. **Use HTTPS** - Webhooks should only be sent to secure endpoints
3. **Idempotency** - Handle duplicate webhooks gracefully
4. **Logging** - Log all webhook events for debugging
5. **Error handling** - Return 200 even if processing fails (to prevent retries flooding)

## Testing

Use Lemon Squeezy's test mode and test webhook feature to verify your implementation before going live.

```bash
# Test webhook locally with ngrok
ngrok http 3000

# Then update your webhook URL in Lemon Squeezy to the ngrok URL
```
