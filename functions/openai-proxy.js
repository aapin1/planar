const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const axios = require('axios');

// Define the OpenAI API key as a secret
const openaiApiKey = defineSecret("OPENAI_API_KEY");

// Function to proxy requests to OpenAI API
exports.proxyOpenAI = onRequest({
  secrets: [openaiApiKey],
  cors: true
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
    
    // Forward the request to OpenAI
    const openaiResponse = await axios({
      method: 'post',
      url: 'https://api.openai.com/v1/chat/completions',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${apiKey}`
      },
      data: {
        model,
        messages,
        max_tokens: max_tokens || 1000,
        temperature: temperature || 0.7
      },
      validateStatus: () => true // Return response regardless of status code
    });

    // Return the OpenAI response with the same status code
    return res.status(openaiResponse.status).json(openaiResponse.data);
    
  } catch (error) {
    console.error('Error proxying to OpenAI:', error);
    return res.status(500).json({ 
      error: 'Failed to proxy request to OpenAI',
      message: error.message
    });
  }
});
