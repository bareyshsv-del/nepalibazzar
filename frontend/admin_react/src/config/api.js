export const API_BASE_URL = process.env.REACT_APP_API_URL || 'http://localhost:8080/api/v1';

export const getAuthConfig = () => {
  const token = localStorage.getItem('adminToken');
  return {
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
  };
};

export const apiCall = async (method, endpoint, data = null) => {
  const url = `${API_BASE_URL}${endpoint}`;
  const config = getAuthConfig();

  try {
    if (method === 'GET') {
      return await fetch(url, { method: 'GET', ...config });
    } else if (method === 'POST') {
      return await fetch(url, {
        method: 'POST',
        ...config,
        body: JSON.stringify(data),
      });
    } else if (method === 'PUT') {
      return await fetch(url, {
        method: 'PUT',
        ...config,
        body: JSON.stringify(data),
      });
    } else if (method === 'DELETE') {
      return await fetch(url, { method: 'DELETE', ...config });
    }
  } catch (error) {
    console.error(`API call failed: ${method} ${endpoint}`, error);
    throw error;
  }
};
