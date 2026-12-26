function errorHandler(err, _req, res, _next) {
  const status = err.statusCode || 500;
  const message = status >= 500 ? 'Internal server error' : err.message;
  if (status >= 500) {
    console.error('[server-error]', err);
  }
  res.status(status).json({ error: message });
}

module.exports = { errorHandler };
