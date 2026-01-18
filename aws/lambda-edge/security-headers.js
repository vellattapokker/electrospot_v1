/**
 * Lambda@Edge function to add security headers to CloudFront responses
 * 
 * This function adds security headers to all responses from CloudFront.
 * Deploy this as a Lambda@Edge function with Viewer Response trigger.
 * 
 * Requirements:
 * - Runtime: Node.js 18.x or newer
 * - Trigger: CloudFront Viewer Response
 * - Memory: 128 MB
 * - Timeout: 1 second (Lambda@Edge limit)
 */

exports.handler = async (event) => {
    const response = event.Records[0].cf.response;
    const headers = response.headers;

    // Content Security Policy with all required directives
    const csp = [
        "default-src 'self'",
        "script-src 'self' 'unsafe-inline' 'unsafe-eval' https://maps.googleapis.com https://*.googleapis.com",
        "object-src 'none'",
        "base-uri 'self'",
        "frame-src 'self' https://maps.googleapis.com",
        "frame-ancestors 'none'",
        "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com",
        "font-src 'self' https://fonts.gstatic.com data:",
        "img-src 'self' data: https:",
        "connect-src 'self' https://maps.googleapis.com https://*.googleapis.com"
    ].join('; ');

    // Add security headers
    headers['content-security-policy'] = [{ value: csp }];
    headers['x-frame-options'] = [{ value: 'DENY' }];
    headers['x-content-type-options'] = [{ value: 'nosniff' }];
    headers['x-xss-protection'] = [{ value: '1; mode=block' }];
    headers['referrer-policy'] = [{ value: 'strict-origin-when-cross-origin' }];
    headers['permissions-policy'] = [{ value: 'geolocation=(), microphone=(), camera=()' }];
    headers['strict-transport-security'] = [{ value: 'max-age=31536000; includeSubDomains; preload' }];
    
    // Remove server information headers
    delete headers['server'];
    delete headers['x-powered-by'];
    delete headers['via'];

    return response;
};

