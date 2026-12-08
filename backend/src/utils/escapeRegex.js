/**
 * Escape user text so it can be used inside a regular expression as plain text.
 * Without this, input like "C++" or "(" is read as a pattern and can throw or mismatch.
 */
const escapeRegex = (text) => String(text).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

module.exports = escapeRegex;
