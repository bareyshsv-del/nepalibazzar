// localStorage helpers for admin authentication

const STORAGE_KEYS = {
  TOKEN: 'adminToken',
  USER: 'adminUser',
};

export const authStorage = {
  // Store authentication data
  setAuth: (token, user) => {
    localStorage.setItem(STORAGE_KEYS.TOKEN, token);
    localStorage.setItem(STORAGE_KEYS.USER, JSON.stringify(user));
  },

  // Get authentication data
  getAuth: () => {
    const token = localStorage.getItem(STORAGE_KEYS.TOKEN);
    const user = localStorage.getItem(STORAGE_KEYS.USER);
    return {
      token,
      user: user ? JSON.parse(user) : null,
    };
  },

  // Get token only
  getToken: () => localStorage.getItem(STORAGE_KEYS.TOKEN),

  // Get user only
  getUser: () => {
    const user = localStorage.getItem(STORAGE_KEYS.USER);
    return user ? JSON.parse(user) : null;
  },

  // Check if authenticated
  isAuthenticated: () => {
    return !!localStorage.getItem(STORAGE_KEYS.TOKEN);
  },

  // Clear all auth data
  clearAuth: () => {
    localStorage.removeItem(STORAGE_KEYS.TOKEN);
    localStorage.removeItem(STORAGE_KEYS.USER);
  },

  // Clear specific key
  clear: (key) => {
    localStorage.removeItem(key);
  },
};

export default authStorage;
