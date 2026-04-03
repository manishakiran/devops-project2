const express = require('express');
const app = express();

app.get('/', (req, res) => {
  res.send('user-service is running íº€');
});

app.listen(3000, () => console.log('user-service running on port 3000'));
