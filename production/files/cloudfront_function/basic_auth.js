import cf from 'cloudfront';

const kvs = cf.kvs();

async function handler(event) {
  const request = event.request;
  const headers = request.headers;

  if (!headers.authorization || headers.authorization.value.indexOf('Basic ') !== 0) {
    return __unauthorizedResponse();
  }

  let decoded;
  try {
    decoded = atob(headers.authorization.value.slice(6));
  } catch (error) {
    return __unauthorizedResponse();
  }

  const separator = decoded.indexOf(':');
  if (separator < 0) {
    return __unauthorizedResponse();
  }

  const expectedUsername = await kvs.get('basic_auth_username');
  const expectedPassword = await kvs.get('basic_auth_password');

  if (!expectedUsername || !expectedPassword) {
    throw new Error('Basic authentication credentials are not configured');
  }

  if (decoded.slice(0, separator) !== expectedUsername || decoded.slice(separator + 1) !== expectedPassword) {
    return __unauthorizedResponse();
  }

  return request;
}

function __unauthorizedResponse() {

  return {
    statusCode: 401,
    statusDescription: 'Unauthorized',
    headers: {
      'www-authenticate': { value: 'Basic realm="Restricted"' }
    },
  };
}

