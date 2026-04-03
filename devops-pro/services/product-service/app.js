const express = require('express');
const app = express();

app.get('/', (req, res) => {
  res.send('product-service is running íº€');
});

app.listen(3000, () => console.log('product-service running on port 3000'));
