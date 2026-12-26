import {
  API_BASE_URL,
  ApiClientError,
  clearStoredAccessToken,
  getStoredAccessToken,
  setStoredAccessToken,
  type ApiResponse,
} from './client';
import type {
  AuthResponseData,
  LoginPayload,
  RegisterPayload,
  UserSummary,
} from '../types/auth';

export function getStoredToken(): string | null {
  return getStoredAccessToken();
}

export function setStoredToken(token: string): void {
  setStoredAccessToken(token);
}

export function clearStoredToken(): void {
  clearStoredAccessToken();
}

/**
 * Helper to parse backend error responses safely without exposing raw HTML/stack traces.
 */
async function extractErrorMessage(response: Response, fallback: string): Promise<string> {
  if (response.status >= 500) {
    return 'A server error occurred. Please try again later.';
  }
  try {
    const errorJson = (await response.json()) as Partial<ApiResponse<unknown>>;
    if (errorJson && typeof errorJson.message === 'string' && errorJson.message.trim().length > 0) {
      return errorJson.message.trim();
    }
  } catch {
    // Not valid JSON, use fallback
  }
  return fallback;
}

/**
 * Register a new user account.
 * Note: Server strictly assigns ROLE_DEVELOPER.
 */
export async function register(payload: RegisterPayload): Promise<AuthResponseData> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE_URL}/auth/register`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });
  } catch {
    throw new ApiClientError('Unable to reach the server. Please check your connection and try again.', 0);
  }

  if (!response.ok) {
    const message = await extractErrorMessage(response, 'Registration failed. Please check your details.');
    throw new ApiClientError(message, response.status);
  }

  const json = (await response.json()) as ApiResponse<AuthResponseData>;
  return json.data;
}

/**
 * Authenticate with username or email and password.
 */
export async function login(payload: LoginPayload): Promise<AuthResponseData> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE_URL}/auth/login`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(payload),
    });
  } catch {
    throw new ApiClientError('Unable to reach the server. Please check your connection and try again.', 0);
  }

  if (!response.ok) {
    const message = await extractErrorMessage(response, 'Invalid username/email or password.');
    throw new ApiClientError(message, response.status);
  }

  const json = (await response.json()) as ApiResponse<AuthResponseData>;
  return json.data;
}

/**
 * Retrieve current user profile using the stored or provided JWT.
 */
export async function getCurrentUser(tokenOverride?: string): Promise<UserSummary> {
  const token = tokenOverride ?? getStoredToken();
  if (!token) {
    throw new ApiClientError('No authentication token available', 401);
  }

  let response: Response;
  try {
    response = await fetch(`${API_BASE_URL}/auth/me`, {
      method: 'GET',
      headers: {
        Authorization: `Bearer ${token}`,
      },
    });
  } catch {
    throw new ApiClientError('Unable to reach the server. Please check your connection and try again.', 0);
  }

  if (response.status === 401) {
    if (!tokenOverride || tokenOverride === getStoredToken()) {
      clearStoredToken();
    }
    throw new ApiClientError('Session expired or unauthorized', 401);
  }

  if (!response.ok) {
    const message = await extractErrorMessage(response, 'Failed to load user profile.');
    throw new ApiClientError(message, response.status);
  }

  const json = (await response.json()) as ApiResponse<UserSummary>;
  return json.data;
}
