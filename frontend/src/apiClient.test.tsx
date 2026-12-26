import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { fireEvent, render, screen, waitFor } from '@testing-library/react';
import { useState } from 'react';
import {
  AUTH_UNAUTHORIZED_EVENT,
  ApiClientError,
  TOKEN_STORAGE_KEY,
  apiRequest,
  apiRequestVoid,
  clearStoredAccessToken,
  getStoredAccessToken,
  setStoredAccessToken,
} from './api/client';
import * as authApi from './api/auth';
import { AuthProvider, useAuth } from './context/AuthContext';

function AuthTestHarness() {
  const { isAuthenticated, user, error, login } = useAuth();
  const [caughtError, setCaughtError] = useState<string | null>(null);

  return (
    <div>
      <span data-testid="auth-state">{isAuthenticated ? `authenticated:${user?.username}` : 'anonymous'}</span>
      <span data-testid="auth-error">{error ?? 'none'}</span>
      <span data-testid="caught-error">{caughtError ?? 'none'}</span>
      <button
        type="button"
        onClick={async () => {
          setCaughtError(null);
          try {
            await login({ usernameOrEmail: 'wrong', password: 'bad' });
          } catch (err) {
            setCaughtError(err instanceof Error ? err.message : 'failed');
          }
        }}
      >
        Attempt Bad Login
      </button>
    </div>
  );
}

describe('API client error handling & auth lifecycle', () => {
  beforeEach(() => {
    localStorage.clear();
  });

  afterEach(() => {
    vi.restoreAllMocks();
    localStorage.clear();
  });

  it('attaches stored bearer token and unwraps ApiResponse data on success', async () => {
    setStoredAccessToken('jwt-abc-123');
    expect(getStoredAccessToken()).toBe('jwt-abc-123');

    const fetchSpy = vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ success: true, message: 'OK', data: { name: 'Alpha' } }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      })
    );

    const data = await apiRequest<{ name: string }>('/projects/1');
    expect(data).toEqual({ name: 'Alpha' });

    const [, init] = fetchSpy.mock.calls[0];
    const headers = new Headers(init?.headers);
    expect(headers.get('Authorization')).toBe('Bearer jwt-abc-123');

    clearStoredAccessToken();
    expect(getStoredAccessToken()).toBeNull();
  });

  it.each([
    [400, 'Invalid query parameter'],
    [401, 'Authentication is required to access this resource.'],
    [403, 'You do not have permission to access this resource.'],
    [404, 'Project not found with id: 123'],
    [409, 'A conflicting record already exists.'],
  ])('surfaces friendly ApiResponse message for HTTP %i', async (status, message) => {
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ success: false, message, data: null }), {
        status,
        headers: { 'Content-Type': 'application/json' },
      })
    );

    await expect(apiRequest('/test', {}, 'Fallback error')).rejects.toMatchObject({
      name: 'ApiClientError',
      status,
      message,
    });
  });

  it.each([
    [401, 'Your session has expired or you are not authenticated.'],
    [403, 'You do not have permission to perform this action.'],
    [404, 'The requested resource was not found.'],
    [500, 'A server error occurred. Please try again later.'],
  ])('provides user-friendly defaults when HTTP %i omits message', async (status, expectedMessage) => {
    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ success: false, data: null }), {
        status,
        headers: { 'Content-Type': 'application/json' },
      })
    );

    await expect(apiRequest('/test', {}, 'Operation failed')).rejects.toMatchObject({
      name: 'ApiClientError',
      status,
      message: expectedMessage,
    });
  });

  it('hides JSON 500 internal details and non-JSON HTML 5xx proxy bodies', async () => {
    vi.spyOn(globalThis, 'fetch')
      .mockResolvedValueOnce(
        new Response(
          JSON.stringify({ success: false, message: 'PSQLException: secret table details', data: null }),
          { status: 500, headers: { 'Content-Type': 'application/json' } }
        )
      )
      .mockResolvedValueOnce(
        new Response('<html><body><h1>502 Bad Gateway nginx/1.25 SQL Exception</h1></body></html>', {
          status: 502,
          headers: { 'Content-Type': 'text/html' },
        })
      );

    await expect(apiRequest('/projects', {}, 'Unable to load projects')).rejects.toMatchObject({
      status: 500,
      message: 'A server error occurred. Please try again later.',
    });

    await expect(apiRequest('/projects', {}, 'Unable to load projects')).rejects.toMatchObject({
      status: 502,
      message: 'A server error occurred. Please try again later.',
    });
  });

  it('clears stored token and emits AUTH_UNAUTHORIZED_EVENT on protected 401', async () => {
    setStoredAccessToken('expired-jwt');
    const listener = vi.fn();
    window.addEventListener(AUTH_UNAUTHORIZED_EVENT, listener);

    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(JSON.stringify({ success: false, message: 'Authentication required' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      })
    );

    try {
      await expect(apiRequest('/organizations')).rejects.toThrow(ApiClientError);
      expect(localStorage.getItem(TOKEN_STORAGE_KEY)).toBeNull();
      expect(listener).toHaveBeenCalledTimes(1);
    } finally {
      window.removeEventListener(AUTH_UNAUTHORIZED_EVENT, listener);
    }
  });

  it('does NOT clear stored session or trigger logout when login fails with 401', async () => {
    setStoredAccessToken('existing-valid-session-jwt');
    const listener = vi.fn();
    window.addEventListener(AUTH_UNAUTHORIZED_EVENT, listener);

    vi.spyOn(globalThis, 'fetch').mockResolvedValue(
      new Response(
        JSON.stringify({ success: false, message: 'Invalid username/email or password.', data: null }),
        { status: 401, headers: { 'Content-Type': 'application/json' } }
      )
    );

    try {
      await expect(
        authApi.login({ usernameOrEmail: 'dev@test.com', password: 'wrong-password' })
      ).rejects.toMatchObject({
        name: 'ApiClientError',
        status: 401,
        message: 'Invalid username/email or password.',
      });

      expect(localStorage.getItem(TOKEN_STORAGE_KEY)).toBe('existing-valid-session-jwt');
      expect(listener).not.toHaveBeenCalled();
    } finally {
      window.removeEventListener(AUTH_UNAUTHORIZED_EVENT, listener);
    }
  });

  it('keeps an existing authenticated AuthProvider session intact after failed login, while protected 401 logs out cleanly', async () => {
    setStoredAccessToken('valid-user-jwt');
    vi.spyOn(authApi, 'getCurrentUser').mockResolvedValue({
      id: 'user-1',
      email: 'dev@test.com',
      username: 'devuser',
      fullName: 'Dev User',
      roles: ['ROLE_DEVELOPER'],
    });
    vi.spyOn(authApi, 'login').mockRejectedValue(
      new ApiClientError('Invalid username/email or password.', 401)
    );

    render(
      <AuthProvider>
        <AuthTestHarness />
      </AuthProvider>
    );

    await waitFor(() => {
      expect(screen.getByTestId('auth-state')).toHaveTextContent('authenticated:devuser');
    });

    fireEvent.click(screen.getByRole('button', { name: 'Attempt Bad Login' }));

    await waitFor(() => {
      expect(screen.getByTestId('auth-error')).toHaveTextContent('Invalid username/email or password.');
      expect(screen.getByTestId('caught-error')).toHaveTextContent('Invalid username/email or password.');
    });
    expect(screen.getByTestId('auth-state')).toHaveTextContent('authenticated:devuser');
    expect(getStoredAccessToken()).toBe('valid-user-jwt');

    vi.spyOn(globalThis, 'fetch').mockResolvedValueOnce(
      new Response(JSON.stringify({ success: false, message: 'Token expired' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      })
    );
    await expect(apiRequest('/projects')).rejects.toThrow(ApiClientError);

    await waitFor(() => {
      expect(screen.getByTestId('auth-state')).toHaveTextContent('anonymous');
      expect(screen.getByTestId('auth-error')).toHaveTextContent('Your session has expired. Please sign in again.');
    });
    expect(getStoredAccessToken()).toBeNull();
  });

  it('converts network errors into friendly ApiClientError', async () => {
    vi.spyOn(globalThis, 'fetch').mockRejectedValue(new TypeError('Failed to fetch'));

    try {
      await apiRequest('/projects', {}, 'Unable to load projects');
      expect.fail('Expected apiRequest to reject');
    } catch (err) {
      expect(err).toBeInstanceOf(ApiClientError);
      const apiErr = err as ApiClientError;
      expect(apiErr.message).not.toContain('TypeError');
    }
  });

  it('handles apiRequestVoid 204 success and 401 unauthorized event', async () => {
    setStoredAccessToken('valid-token');
    vi.spyOn(globalThis, 'fetch').mockResolvedValueOnce(new Response(null, { status: 204 }));
    await expect(apiRequestVoid('/sprints/1', { method: 'DELETE' })).resolves.toBeUndefined();
    expect(getStoredAccessToken()).toBe('valid-token');

    const listener = vi.fn();
    window.addEventListener(AUTH_UNAUTHORIZED_EVENT, listener);
    vi.spyOn(globalThis, 'fetch').mockResolvedValueOnce(
      new Response(JSON.stringify({ success: false, message: 'Unauthorized' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      })
    );

    try {
      await expect(apiRequestVoid('/sprints/1', { method: 'DELETE' })).rejects.toThrow(ApiClientError);
      expect(getStoredAccessToken()).toBeNull();
      expect(listener).toHaveBeenCalledTimes(1);
    } finally {
      window.removeEventListener(AUTH_UNAUTHORIZED_EVENT, listener);
    }
  });
});
