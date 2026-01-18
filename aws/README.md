# AWS Security Headers Configuration

This directory contains configurations for implementing security headers on AWS CloudFront.

## Security Headers Implemented

✅ **Clickjacking Protection**: `X-Frame-Options: DENY` and CSP `frame-ancestors 'none'`
✅ **Content Type Sniffing Prevention**: `X-Content-Type-Options: nosniff`
✅ **Content Security Policy (CSP)**: Complete CSP with `script-src`, `object-src`, `base-uri`, `frame-src` directives
✅ **Server Banner Hiding**: Removes `Server`, `X-Powered-By`, and `Via` headers
✅ **Additional Security Headers**: HSTS, Referrer Policy, Permissions Policy, XSS Protection

## Option 1: CloudFront Response Headers Policy (Recommended)

This is the easiest and most cost-effective method. CloudFront Response Headers Policy is a built-in feature.

### Steps:

1. **Via AWS Console:**
   - Go to CloudFront → Response headers policies
   - Click "Create response headers policy"
   - Name: `ElectrospotSecurityHeaders`
   - Configure security headers:
     - **Frame options**: DENY
     - **Content type options**: Enabled
     - **Strict transport security**: Max age 31536000, Include subdomains, Preload
     - **XSS protection**: Protection enabled, Mode block enabled
     - **Referrer policy**: strict-origin-when-cross-origin
   - Under **Custom headers**, add:
     - **Content-Security-Policy**: `default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval' https://maps.googleapis.com https://*.googleapis.com; object-src 'none'; base-uri 'self'; frame-src 'self' https://maps.googleapis.com; frame-ancestors 'none'; style-src 'self' 'unsafe-inline' https://fonts.googleapis.com; font-src 'self' https://fonts.gstatic.com data:; img-src 'self' data: https:; connect-src 'self' https://maps.googleapis.com https://*.googleapis.com;`
     - **Permissions-Policy**: `geolocation=(), microphone=(), camera=()`
     - **Server**: (empty value to remove)
     - **X-Powered-By**: (empty value to remove)
   - Save the policy
   - Edit your CloudFront distribution
   - Under "Behaviors", edit your default behavior
   - Under "Response headers policy", select the created policy
   - Save changes and wait for distribution to deploy

2. **Via CloudFormation:**
   ```bash
   aws cloudformation create-stack \
     --stack-name electrospot-security-headers \
     --template-body file://cloudformation/security-headers.yaml \
     --parameters ParameterKey=DistributionId,ParameterValue=YOUR_DISTRIBUTION_ID
   ```

## Option 2: Lambda@Edge Function

For more control or if Response Headers Policy is not available in your region.

### Steps:

1. **Create Lambda Function:**
   - Go to Lambda → Create function
   - Name: `security-headers-edge`
   - Runtime: Node.js 18.x
   - Create function

2. **Upload Code:**
   - Copy the code from `lambda-edge/security-headers.js`
   - Paste into the Lambda function code editor
   - Deploy

3. **Configure Lambda@Edge:**
   - In the Lambda function, go to "Configuration" → "Triggers"
   - Add trigger: CloudFront
   - Distribution: Select your CloudFront distribution
   - CloudFront event: Viewer Response
   - Deploy to CloudFront edge locations
   - Note: This will take 5-15 minutes to deploy globally

4. **Publish Lambda Version:**
   - In Lambda, go to "Versions" → "Publish new version"
   - Use this version in CloudFront

5. **Attach to CloudFront:**
   - Go to CloudFront → Your distribution → Behaviors
   - Edit the behavior
   - Under "Lambda@Edge", add "Viewer Response" function
   - Select the Lambda function and published version

## Option 3: AWS WAF (Web Application Firewall)

For DDoS protection and additional security:

### AWS WAF Setup:

1. **Create WAF Web ACL:**
   - Go to AWS WAF & Shield → Web ACLs
   - Click "Create web ACL"
   - Name: `electrospot-waf`
   - Resource type: CloudFront distributions
   - Add your CloudFront distribution

2. **Configure Managed Rules:**
   - Add AWS Managed Rules:
     - **AWSManagedRulesCommonRuleSet** - Protects against common vulnerabilities
     - **AWSManagedRulesKnownBadInputsRuleSet** - Protects against known bad inputs
     - **AWSManagedRulesLinuxRuleSet** - Protects against Linux-specific attacks
     - **AWSManagedRulesSQLiRuleSet** - Protects against SQL injection
     - **AWSManagedRulesUnixRuleSet** - Protects against Unix-specific attacks

3. **Configure Rate Limiting (Optional):**
   - Add rate-based rule
   - Limit: 2000 requests per 5 minutes per IP
   - Action: Block

4. **Attach to CloudFront:**
   - Associate the WAF Web ACL with your CloudFront distribution

### Cost Considerations:

- **CloudFront Response Headers Policy**: Free
- **Lambda@Edge**: ~$0.60 per million requests (first 10M requests free tier)
- **AWS WAF**: ~$1.00 per million web requests ($5 minimum monthly)

## Verification

After deploying, verify the headers are present:

```bash
curl -I https://your-domain.com
```

You should see:
- `Content-Security-Policy`
- `X-Frame-Options: DENY`
- `X-Content-Type-Options: nosniff`
- `Strict-Transport-Security`
- `Referrer-Policy`
- `Permissions-Policy`
- No `Server` or `X-Powered-By` headers

## Testing

Use online tools to verify:
- https://securityheaders.com
- https://observatory.mozilla.org
- https://www.ssllabs.com/ssltest/

## Notes

- Changes to CloudFront distributions take 5-15 minutes to propagate
- Lambda@Edge deployments also take 5-15 minutes globally
- CSP may need adjustment based on your specific requirements
- Test thoroughly after deployment to ensure your app still works correctly

