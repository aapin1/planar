// Simple script to test OpenAI API connection
const https = require('https');

// The API key to test
const apiKey = '***REMOVED***';

// Request data
const data = JSON.stringify({
  model: 'gpt-3.5-turbo',
  messages: [
    { role: 'user', content: 'Hello' }
  ],
  max_tokens: 5
});

// Request options
const options = {
  hostname: 'api.openai.com',
  port: 443,
  path: '/v1/chat/completions',
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${apiKey}`,
    'Content-Length': data.length
  }
};

console.log('Testing OpenAI API connection...');
console.log(`API key length: ${apiKey.length}`);
console.log(`API key starts with: ${apiKey.substring(0, 10)}...`);

// Make the request
const req = https.request(options, (res) => {
  console.log(`Status Code: ${res.statusCode}`);
  
  let responseData = '';
  
  res.on('data', (chunk) => {
    responseData += chunk;
  });
  
  res.on('end', () => {
    console.log('Response Headers:', res.headers);
    console.log('Response Body:', responseData);
    
    try {
      const parsedData = JSON.parse(responseData);
      console.log('Parsed Response:', JSON.stringify(parsedData, null, 2));
    } catch (e) {
      console.error('Error parsing response:', e);
    }
  });
});

req.on('error', (error) => {
  console.error('Error:', error);
});

// Write data to request body
req.write(data);
req.end();
