import React, { useState, useEffect, useRef } from 'react';
import { useNavigate } from 'react-router-dom';
import axios from 'axios';
import '../styles/AdminManagement.css';
import { API_BASE_URL, getAuthConfig } from '../config/api';

const AdminManagement = ({ user, onLogout }) => {
  const navigate = useNavigate();
  const hasLoadedRef = useRef(false);
  const [admins, setAdmins] = useState([]);
  const [pendingInvitations, setPendingInvitations] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  const [showInviteDialog, setShowInviteDialog] = useState(false);
  const [inviteFormData, setInviteFormData] = useState({
    email: '',
    role: 'ADMIN',
  });
  const [submitLoading, setSubmitLoading] = useState(false);
  const [inviteError, setInviteError] = useState('');
  const [showEditDialog, setShowEditDialog] = useState(false);
  const [editingAdmin, setEditingAdmin] = useState(null);
  const [editFormData, setEditFormData] = useState({
    role: '',
  });
  const [editLoading, setEditLoading] = useState(false);
  const [editError, setEditError] = useState('');

  useEffect(() => {
    // Prevent React StrictMode from calling twice in development
    if (!hasLoadedRef.current) {
      hasLoadedRef.current = true;
      loadAdmins();
      loadPendingInvitations();
    }
  }, []);

  const loadAdmins = async () => {
    try {
      setLoading(true);
      const response = await axios.get(
        `${API_BASE_URL}/admin/admins`,
        getAuthConfig()
      );
      setAdmins(response.data.data || []);
    } catch (err) {
      setError('Failed to load admins');
    } finally {
      setLoading(false);
    }
  };

  const loadPendingInvitations = async () => {
    try {
      const token = localStorage.getItem('adminToken');
      if (!token) {
        return;
      }

      const response = await axios.get(
        `${API_BASE_URL}/admin/invitations/pending`,
        getAuthConfig()
      );
      setPendingInvitations(response.data.data || []);
    } catch (err) {
      // Silently fail if pending invitations endpoint is not available
    }
  };

  const handleSendInvitation = async (e) => {
    e.preventDefault();
    setInviteError('');

    // Check if user is authenticated
    const token = localStorage.getItem('adminToken');
    if (!token) {
      setInviteError('Not authenticated. Please log in first.');
      return;
    }

    if (!inviteFormData.email.trim()) {
      setInviteError('Email is required');
      return;
    }

    if (!inviteFormData.email.includes('@')) {
      setInviteError('Invalid email address');
      return;
    }

    setSubmitLoading(true);
    try {
      const payload = {
        email: inviteFormData.email.trim(),
        role: inviteFormData.role,
      };

      await axios.post(
        `${API_BASE_URL}/admin/invitations/send`,
        payload,
        getAuthConfig()
      );

      setSuccess('Invitation sent successfully!');
      setInviteFormData({ email: '', role: 'ADMIN' });
      setShowInviteDialog(false);
      loadPendingInvitations();
      setTimeout(() => setSuccess(''), 3000);
    } catch (err) {
      setInviteError(err.response?.data?.error || 'Failed to send invitation');
    } finally {
      setSubmitLoading(false);
    }
  };

  const handleResendInvitation = async (invitationId) => {
    const token = localStorage.getItem('adminToken');
    if (!token) {
      setError('Not authenticated. Please log in first.');
      return;
    }

    try {
      await axios.post(
        `${API_BASE_URL}/admin/invitations/${invitationId}/resend`,
        {},
        getAuthConfig()
      );

      setSuccess('Invitation resent successfully!');
      loadPendingInvitations();
      setTimeout(() => setSuccess(''), 3000);
    } catch (err) {
      setError(err.response?.data?.error || 'Failed to resend invitation');
    }
  };

  const handleCancelInvitation = async (invitationId) => {
    const token = localStorage.getItem('adminToken');
    if (!token) {
      setError('Not authenticated. Please log in first.');
      return;
    }

    if (window.confirm('Are you sure you want to cancel this invitation?')) {
      try {
        await axios.delete(
          `${API_BASE_URL}/admin/invitations/${invitationId}`,
          getAuthConfig()
        );

        setSuccess('Invitation cancelled');
        loadPendingInvitations();
        setTimeout(() => setSuccess(''), 3000);
      } catch (err) {
        setError(err.response?.data?.error || 'Failed to cancel invitation');
      }
    }
  };

  const handleEditAdmin = (admin) => {
    setEditingAdmin(admin);
    setEditFormData({ role: admin.role });
    setEditError('');
    setShowEditDialog(true);
  };

  const handleSaveRoleChange = async () => {
    if (!editingAdmin) return;

    const token = localStorage.getItem('adminToken');
    if (!token) {
      setEditError('Not authenticated. Please log in first.');
      return;
    }

    if (editingAdmin.is_super_admin) {
      setEditError('Cannot change the role of a Super Admin.');
      return;
    }

    setEditLoading(true);
    try {
      await axios.put(
        `${API_BASE_URL}/admin/admins/${editingAdmin.id}/role`,
        { role_id: editFormData.role },
        getAuthConfig()
      );

      setSuccess('Admin role updated successfully!');
      setShowEditDialog(false);
      loadAdmins();
      setTimeout(() => setSuccess(''), 3000);
    } catch (err) {
      setEditError(err.response?.data?.error || 'Failed to update admin role');
    } finally {
      setEditLoading(false);
    }
  };

  const handleRemoveAdmin = async () => {
    if (!editingAdmin) return;

    const token = localStorage.getItem('adminToken');
    if (!token) {
      setEditError('Not authenticated. Please log in first.');
      return;
    }

    if (editingAdmin.is_super_admin) {
      setEditError('Cannot remove a Super Admin.');
      return;
    }

    if (!window.confirm(`Are you sure you want to remove ${editingAdmin.email}? This cannot be undone.`)) {
      return;
    }

    setEditLoading(true);
    try {
      await axios.post(
        `${API_BASE_URL}/admin/admins/${editingAdmin.id}/deactivate`,
        { reason: 'Removed by administrator' },
        getAuthConfig()
      );

      setSuccess('Admin removed successfully!');
      setShowEditDialog(false);
      loadAdmins();
      setTimeout(() => setSuccess(''), 3000);
    } catch (err) {
      setEditError(err.response?.data?.error || 'Failed to remove admin');
    } finally {
      setEditLoading(false);
    }
  };

  const handleLogout = () => {
    onLogout();
    navigate('/login');
  };

  const goToDashboard = () => {
    navigate('/dashboard');
  };

  const getStatusBadge = (status) => {
    switch (status) {
      case 'ACTIVE':
        return <span className="badge badge-active">Active</span>;
      case 'SUSPENDED':
        return <span className="badge badge-suspended">Suspended</span>;
      case 'DEACTIVATED':
        return <span className="badge badge-deactivated">Deactivated</span>;
      default:
        return <span className="badge">{status}</span>;
    }
  };

  const getInvitationStatusBadge = (status) => {
    switch (status) {
      case 'PENDING':
        return <span className="badge badge-pending">Pending</span>;
      case 'ACCEPTED':
        return <span className="badge badge-active">Accepted</span>;
      case 'EXPIRED':
        return <span className="badge badge-expired">Expired</span>;
      case 'CANCELLED':
        return <span className="badge badge-cancelled">Cancelled</span>;
      default:
        return <span className="badge">{status}</span>;
    }
  };

  return (
    <div className="admin-management-container">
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

      <div className="admin-management-content">
        <div className="header">
          <div className="header-title">
            <button className="back-button" onClick={goToDashboard}>
              ← Back to Dashboard
            </button>
            <h2>Manage Administrators</h2>
            <button 
              className="btn-primary"
              onClick={() => setShowInviteDialog(true)}
            >
              + Send Invitation
            </button>
          </div>
        </div>

        {error && <div className="error-message">{error}</div>}
        {success && <div className="success-message">{success}</div>}

        {/* Send Invitation Dialog */}
        {showInviteDialog && (
          <div className="modal-overlay" onClick={() => setShowInviteDialog(false)}>
            <div className="modal-dialog" onClick={(e) => e.stopPropagation()}>
              <div className="modal-header">
                <h3>Send Admin Invitation</h3>
                <button
                  className="modal-close-btn"
                  onClick={() => setShowInviteDialog(false)}
                  type="button"
                >
                  ×
                </button>
              </div>

              {inviteError && <div className="form-error-message">{inviteError}</div>}

              <form onSubmit={handleSendInvitation} className="invite-form">
                <div className="form-group">
                  <label>Email Address *</label>
                  <input
                    type="email"
                    value={inviteFormData.email}
                    onChange={(e) =>
                      setInviteFormData({ ...inviteFormData, email: e.target.value })
                    }
                    placeholder="admin@example.com"
                    required
                  />
                </div>

                <div className="form-group">
                  <label>Role *</label>
                  <select
                    value={inviteFormData.role}
                    onChange={(e) =>
                      setInviteFormData({ ...inviteFormData, role: e.target.value })
                    }
                  >
                    <option value="ADMIN">Administrator</option>
                    <option value="MANAGER">Manager</option>
                    <option value="EDITOR">Editor</option>
                    <option value="VIEWER">Viewer</option>
                  </select>
                </div>

                <div className="modal-actions">
                  <button
                    type="button"
                    className="btn-cancel"
                    onClick={() => setShowInviteDialog(false)}
                    disabled={submitLoading}
                  >
                    Cancel
                  </button>
                  <button
                    type="submit"
                    className="btn-submit"
                    disabled={submitLoading}
                  >
                    {submitLoading ? 'Sending...' : 'Send Invitation'}
                  </button>
                </div>
              </form>
            </div>
          </div>
        )}

        {/* Edit Admin Dialog */}
        {showEditDialog && editingAdmin && (
          <div className="modal-overlay" onClick={() => setShowEditDialog(false)}>
            <div className="modal-dialog" onClick={(e) => e.stopPropagation()}>
              <div className="modal-header">
                <h3>Edit Administrator</h3>
                <button
                  className="modal-close-btn"
                  onClick={() => setShowEditDialog(false)}
                  type="button"
                >
                  ×
                </button>
              </div>

              {editError && <div className="form-error-message">{editError}</div>}

              <div className="modal-content" style={{ padding: '20px' }}>
                <div className="form-group">
                  <label>Email</label>
                  <input
                    type="email"
                    value={editingAdmin.email}
                    disabled
                    style={{ backgroundColor: '#f5f5f5', cursor: 'not-allowed' }}
                  />
                </div>

                <div className="form-group">
                  <label>Full Name</label>
                  <input
                    type="text"
                    value={editingAdmin.full_name || '-'}
                    disabled
                    style={{ backgroundColor: '#f5f5f5', cursor: 'not-allowed' }}
                  />
                </div>

                <div className="form-group">
                  <label>Current Role</label>
                  <input
                    type="text"
                    value={editingAdmin.role || '-'}
                    disabled
                    style={{ backgroundColor: '#f5f5f5', cursor: 'not-allowed' }}
                  />
                </div>

                {!editingAdmin.is_super_admin && (
                  <div className="form-group">
                    <label>Change Role To *</label>
                    <select
                      value={editFormData.role}
                      onChange={(e) =>
                        setEditFormData({ role: e.target.value })
                      }
                    >
                      <option value="">-- Select Role --</option>
                      <option value="ADMIN">Administrator</option>
                      <option value="MANAGER">Manager</option>
                      <option value="EDITOR">Editor</option>
                      <option value="VIEWER">Viewer</option>
                    </select>
                  </div>
                )}

                {editingAdmin.is_super_admin && (
                  <div style={{ 
                    padding: '10px', 
                    backgroundColor: '#fff3cd', 
                    border: '1px solid #ffc107', 
                    borderRadius: '4px',
                    marginBottom: '15px'
                  }}>
                    <strong>Super Admin Status:</strong> Cannot change role or remove super admin accounts.
                  </div>
                )}
              </div>

              <div className="modal-actions">
                <button
                  type="button"
                  className="btn-cancel"
                  onClick={() => setShowEditDialog(false)}
                  disabled={editLoading}
                >
                  Cancel
                </button>

                {!editingAdmin.is_super_admin && (
                  <>
                    <button
                      type="button"
                      className="btn-danger"
                      onClick={handleRemoveAdmin}
                      disabled={editLoading}
                      style={{
                        backgroundColor: '#dc3545',
                        color: 'white',
                        padding: '8px 16px',
                        border: 'none',
                        borderRadius: '4px',
                        cursor: 'pointer',
                        marginLeft: '10px'
                      }}
                    >
                      {editLoading ? 'Removing...' : 'Remove Admin'}
                    </button>

                    <button
                      type="button"
                      className="btn-submit"
                      onClick={handleSaveRoleChange}
                      disabled={editLoading || !editFormData.role}
                      style={{ marginLeft: '10px' }}
                    >
                      {editLoading ? 'Updating...' : 'Update Role'}
                    </button>
                  </>
                )}
              </div>
            </div>
          </div>
        )}

        {/* Pending Invitations Section */}
        {pendingInvitations.length > 0 && (
          <div className="pending-invitations-section">
            <h3>Pending Invitations ({pendingInvitations.length})</h3>
            <table className="invitations-table">
              <thead>
                <tr>
                  <th>Email</th>
                  <th>Role</th>
                  <th>Status</th>
                  <th>Sent Date</th>
                  <th>Expires</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {pendingInvitations.map((inv) => (
                  <tr key={inv.id}>
                    <td>{inv.email}</td>
                    <td>{inv.role || 'ADMIN'}</td>
                    <td>{getInvitationStatusBadge(inv.status)}</td>
                    <td>
                      {new Date(inv.created_at).toLocaleDateString()}
                    </td>
                    <td>
                      {inv.expires_at
                        ? new Date(inv.expires_at).toLocaleDateString()
                        : '-'}
                    </td>
                    <td className="actions-cell">
                      {inv.status === 'PENDING' && (
                        <>
                          <button
                            className="action-btn resend-btn"
                            onClick={() => handleResendInvitation(inv.id)}
                            title="Resend invitation"
                          >
                            Resend
                          </button>
                          <button
                            className="action-btn cancel-btn"
                            onClick={() => handleCancelInvitation(inv.id)}
                            title="Cancel invitation"
                          >
                            Cancel
                          </button>
                        </>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        <div className="admins-table-container">
          {loading ? (
            <div className="loading-message">Loading admins...</div>
          ) : admins.length === 0 ? (
            <div className="empty-message">No administrators found</div>
          ) : (
            <table className="admins-table">
              <thead>
                <tr>
                  <th>Email</th>
                  <th>Full Name</th>
                  <th>Role</th>
                  <th>Status</th>
                  <th>Super Admin</th>
                  <th>Last Login</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {admins.map((admin) => (
                  <tr key={admin.id}>
                    <td className="email-cell">{admin.email}</td>
                    <td>{admin.full_name || '-'}</td>
                    <td>{admin.role || '-'}</td>
                    <td>{getStatusBadge(admin.status)}</td>
                    <td className="center">
                      {admin.is_super_admin ? '✓' : '-'}
                    </td>
                    <td>
                      {admin.last_login_at
                        ? new Date(admin.last_login_at).toLocaleDateString()
                        : 'Never'}
                    </td>
                    <td className="actions-cell">
                      <button 
                        className="action-btn edit-btn"
                        onClick={() => handleEditAdmin(admin)}
                      >
                        Edit
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}
        </div>

        <div className="admins-summary">
          <h3>Summary</h3>
          <p>Total Administrators: <strong>{admins.length}</strong></p>
          <p>Active: <strong>{admins.filter(a => a.status === 'ACTIVE').length}</strong></p>
          <p>Super Admins: <strong>{admins.filter(a => a.is_super_admin).length}</strong></p>
        </div>
      </div>
    </div>
  );
};

export default AdminManagement;
