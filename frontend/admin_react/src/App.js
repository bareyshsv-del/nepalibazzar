import React, { useState, useEffect } from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import LoginPage from './pages/LoginPage';
import RegisterPage from './pages/RegisterPage';
import Dashboard from './pages/Dashboard';
import AdminManagement from './pages/AdminManagement';
import CategoryManagement from './pages/CategoryManagement';
import ProductManagement from './pages/ProductManagement';
import InactiveProducts from './pages/InactiveProducts';
import ProtectedRoute from './components/ProtectedRoute';
import './styles/App.css';

function App() {
  const [isAuthenticated, setIsAuthenticated] = useState(false);
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  // Check if user is logged in on app load
  useEffect(() => {
    const token = localStorage.getItem('adminToken');
    const userData = localStorage.getItem('adminUser');
    if (token && userData) {
      setIsAuthenticated(true);
      setUser(JSON.parse(userData));
    }
    setLoading(false);
  }, []);

  const handleLogin = (token, userData) => {
    localStorage.setItem('adminToken', token);
    localStorage.setItem('adminUser', JSON.stringify(userData));
    setIsAuthenticated(true);
    setUser(userData);
  };

  const handleLogout = () => {
    localStorage.removeItem('adminToken');
    localStorage.removeItem('adminUser');
    setIsAuthenticated(false);
    setUser(null);
  };

  if (loading) {
    return <div className="loading">Loading...</div>;
  }

  return (
    <Router>
      <Routes>
        <Route 
          path="/login" 
          element={
            isAuthenticated ? <Navigate to="/dashboard" /> : <LoginPage onLogin={handleLogin} />
          } 
        />
        <Route 
          path="/admin/register" 
          element={
            isAuthenticated ? <Navigate to="/dashboard" /> : <RegisterPage />
          } 
        />
        <Route
          path="/dashboard"
          element={
            <ProtectedRoute 
              isAuthenticated={isAuthenticated}
              component={<Dashboard user={user} onLogout={handleLogout} />}
            />
          }
        />
        <Route
          path="/admins"
          element={
            <ProtectedRoute 
              isAuthenticated={isAuthenticated}
              component={<AdminManagement user={user} onLogout={handleLogout} />}
            />
          }
        />
        <Route
          path="/categories"
          element={
            <ProtectedRoute 
              isAuthenticated={isAuthenticated}
              component={<CategoryManagement user={user} onLogout={handleLogout} />}
            />
          }
        />
        <Route
          path="/products"
          element={
            <ProtectedRoute 
              isAuthenticated={isAuthenticated}
              component={<ProductManagement user={user} onLogout={handleLogout} />}
            />
          }
        />
        <Route
          path="/archived-products"
          element={
            <ProtectedRoute 
              isAuthenticated={isAuthenticated}
              component={<InactiveProducts user={user} onLogout={handleLogout} />}
            />
          }
        />
        <Route 
          path="/" 
          element={isAuthenticated ? <Navigate to="/dashboard" /> : <Navigate to="/login" />} 
        />
      </Routes>
    </Router>
  );
}

export default App;
