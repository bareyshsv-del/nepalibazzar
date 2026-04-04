import React, { useState, useEffect, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import axios from 'axios';
import '../styles/Dashboard.css';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const Dashboard = ({ user, onLogout }) => {
  const navigate = useNavigate();
  const hasLoadedRef = useRef(false);
  const [stats, setStats] = useState({
    totalAdmins: 0,
    activeAdmins: 0,
    totalProducts: 0,
    totalCategories: 0,
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    // Prevent React StrictMode from calling twice in development
    if (!hasLoadedRef.current) {
      hasLoadedRef.current = true;
      loadDashboardData();
    }
  }, []);

  const loadDashboardData = async () => {
    try {
      setLoading(true);
      // Try to load admin count
      const response = await axios.get(
        `${API_BASE_URL}/admin/admins`,
        getAuthConfig()
      );
      
      const admins = response.data.data || [];
      setStats({
        totalAdmins: admins.length,
        activeAdmins: admins.filter(a => a.status === 'ACTIVE').length,
        totalProducts: 0,
        totalCategories: 0,
      });
    } catch (err) {
      console.error('Failed to load dashboard data:', err);
      setError('Failed to load dashboard data');
    } finally {
      setLoading(false);
    }
  };

  const handleLogout = () => {
    onLogout();
    navigate('/login');
  };

  const goToAdmins = () => {
    navigate('/admins');
  };

  const goToCategories = () => {
    navigate('/categories');
  };

  const goToProducts = () => {
    navigate('/products');
  };

  const goToArchivedProducts = () => {
    navigate('/archived-products');
  };

  return (
    <div className="dashboard-container">
      <nav className="navbar">
        <div className="navbar-left">
          <h1 className="navbar-title">Nepal Bazaar Admin</h1>
        </div>
        <div className="navbar-right">
          <span className="user-email">{user?.email}</span>
          <button className="logout-button" onClick={handleLogout}>
            Logout
          </button>
        </div>
      </nav>

      <div className="dashboard-content">
        <div className="header">
          <h2>Dashboard</h2>
          <p className="header-subtitle">Welcome back, {user?.fullName || 'Administrator'}</p>
        </div>

        {error && <div className="error-message">{error}</div>}

        <div className="stats-grid">
          <div className="stat-card">
            <h3>Total Admins</h3>
            <div className="stat-value">
              {loading ? '-' : stats.totalAdmins}
            </div>
          </div>
          <div className="stat-card">
            <h3>Active Admins</h3>
            <div className="stat-value">
              {loading ? '-' : stats.activeAdmins}
            </div>
          </div>
          <div className="stat-card">
            <h3>Total Products</h3>
            <div className="stat-value">
              {loading ? '-' : stats.totalProducts}
            </div>
          </div>
          <div className="stat-card">
            <h3>Total Categories</h3>
            <div className="stat-value">
              {loading ? '-' : stats.totalCategories}
            </div>
          </div>
        </div>

        <div className="quick-actions">
          <h3>Quick Actions</h3>
          <div className="action-buttons">
            <button className="action-button" onClick={goToAdmins}>
              Manage Admins
            </button>
            <button className="action-button" onClick={goToProducts}>
              Manage Products
            </button>
            <button className="action-button btn-archived" onClick={goToArchivedProducts}>
              📦 Archived Products
            </button>
            <button className="action-button" onClick={goToCategories}>
              Manage Categories
            </button>
            <button className="action-button" onClick={() => alert('Coming soon')}>
              View Reports
            </button>
          </div>
        </div>

        <div className="admin-info">
          <h3>Your Information</h3>
          <div className="info-grid">
            <div className="info-item">
              <label>Email:</label>
              <span>{user?.email}</span>
            </div>
            <div className="info-item">
              <label>Full Name:</label>
              <span>{user?.fullName || 'N/A'}</span>
            </div>
            <div className="info-item">
              <label>Role:</label>
              <span>{user?.role || 'N/A'}</span>
            </div>
            <div className="info-item">
              <label>Super Admin:</label>
              <span>{user?.isSuperAdmin ? 'Yes' : 'No'}</span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
};

export default Dashboard;
