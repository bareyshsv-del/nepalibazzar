import React, { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import axios from 'axios';
import { API_BASE_URL } from '../config/api';
import './RegisterPage.css';

const RegisterPage = () => {
  const [code, setCode] = useState('');
  const navigate = useNavigate();
  const [formData, setFormData] = useState({
    fullName: '',
    password: '',
    confirmPassword: '',
  });
  const [errors, setErrors] = useState({});
  const [loading, setLoading] = useState(false);
  const [successMessage, setSuccessMessage] = useState('');
  const [apiError, setApiError] = useState('');

  useEffect(() => {
    // Extract invitation code from URL
    const params = new URLSearchParams(window.location.search);
    const invitationCode = params.get('code');
    
    if (!invitationCode) {
      setApiError('Invalid registration link. No invitation code found.');
    } else {
      setCode(invitationCode);
    }
  }, []);

  const validateForm = () => {
    const newErrors = {};

    if (!formData.fullName.trim()) {
      newErrors.fullName = 'Full name is required';
    }

    if (!formData.password) {
      newErrors.password = 'Password is required';
    } else if (formData.password.length < 8) {
      newErrors.password = 'Password must be at least 8 characters';
    }

    if (formData.password !== formData.confirmPassword) {
      newErrors.confirmPassword = 'Passwords do not match';
    }

    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleChange = (e) => {
    const { name, value } = e.target;
    setFormData({
      ...formData,
      [name]: value,
    });
    // Clear error for this field when user starts typing
    if (errors[name]) {
      setErrors({
        ...errors,
        [name]: '',
      });
    }
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    setApiError('');
    setSuccessMessage('');

    if (!validateForm()) {
      return;
    }

    setLoading(true);

    try {
      const response = await axios.post(`${API_BASE_URL}/auth/admin/invitations/accept`, {
        invitation_code: code,
        password: formData.password,
        full_name: formData.fullName,
      });

      if (response.data.success) {
        setSuccessMessage('Registration successful! Redirecting to dashboard...');
        
        // Save token and user data in the same format as LoginPage
        const { token, admin_id, email, full_name, role } = response.data.data;
        
        const userData = {
          id: admin_id,
          email: email,
          fullName: full_name,
          role: role,
          isSuperAdmin: role === 'SUPER_ADMIN',
        };

        localStorage.setItem('adminToken', token);
        localStorage.setItem('adminUser', JSON.stringify(userData));

        // Redirect to dashboard after 2 seconds
        setTimeout(() => {
          navigate('/dashboard');
        }, 2000);
      }
    } catch (error) {
      if (error.response?.data?.error) {
        setApiError(error.response.data.error);
      } else if (error.response?.data?.details) {
        setApiError(error.response.data.details);
      } else {
        setApiError('Registration failed. Please try again.');
      }
    } finally {
      setLoading(false);
    }
  };

  if (!code) {
    return (
      <div className="register-container">
        <div className="register-box">
          <div className="register-header">
            <h1>Invalid Registration Link</h1>
          </div>
          <div className="register-error">
            <p>{apiError || 'No invitation code found.'}</p>
            <p>Please check the link in your invitation email.</p>
          </div>
        </div>
      </div>
    );
  }

  return (
    <div className="register-container">
      <div className="register-box">
        <div className="register-header">
          <h1>Complete Your Registration</h1>
          <p>Welcome to Nepal Bazaar Admin</p>
        </div>

        {apiError && <div className="register-error-banner">{apiError}</div>}
        {successMessage && <div className="register-success-banner">{successMessage}</div>}

        <form onSubmit={handleSubmit} className="register-form">
          <div className="form-group">
            <label>Full Name *</label>
            <input
              type="text"
              name="fullName"
              value={formData.fullName}
              onChange={handleChange}
              placeholder="Enter your full name"
              className={errors.fullName ? 'error' : ''}
            />
            {errors.fullName && <span className="error-text">{errors.fullName}</span>}
          </div>

          <div className="form-group">
            <label>Password *</label>
            <input
              type="password"
              name="password"
              value={formData.password}
              onChange={handleChange}
              placeholder="Enter a strong password (min. 8 characters)"
              className={errors.password ? 'error' : ''}
            />
            {errors.password && <span className="error-text">{errors.password}</span>}
          </div>

          <div className="form-group">
            <label>Confirm Password *</label>
            <input
              type="password"
              name="confirmPassword"
              value={formData.confirmPassword}
              onChange={handleChange}
              placeholder="Confirm your password"
              className={errors.confirmPassword ? 'error' : ''}
            />
            {errors.confirmPassword && <span className="error-text">{errors.confirmPassword}</span>}
          </div>

          <button
            type="submit"
            disabled={loading}
            className="register-button"
          >
            {loading ? 'Creating Account...' : 'Complete Registration'}
          </button>
        </form>

        <div className="register-footer">
          <p>Already have an account? <a href="/admin/login">Log in here</a></p>
        </div>
      </div>
    </div>
  );
};

export default RegisterPage;
