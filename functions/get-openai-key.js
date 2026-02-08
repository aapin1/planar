const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');

// Define secret for OpenAI API key
const openaiApiKey = defineSecret("OPENAI_API_KEY");

// Function to securely provide the OpenAI API key to the client
exports.getOpenAIKey = onRequest({ 
  secrets: [openaiApiKey],
  cors: true
}, (req, res) => {
  try {
    // Get the API key from Secret Manager
    const apiKey = openaiApiKey.value();
    
    if (!apiKey) {
      console.error('OpenAI API key not configured in Secret Manager');
      return res.status(500).json({ error: 'API key not configured' });
    }
    
    // Return the API key to the client
    return res.status(200).json({ key: apiKey });
  } catch (error) {
    console.error('Error retrieving OpenAI API key:', error);
    return res.status(500).json({ error: 'Failed to retrieve API key' });
  }
});
