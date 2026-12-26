/**
 * Standardized API client configuration and error handling.
 */

const API_BASE_URL = import.meta.env.VITE_API_BASE_URL ?? '/api/v1';
export const TOKEN_STORAGE_KEY = 'sdlc_access_token';
export const AUTH_UNAUTHORIZED_EVENT = 'sdlc:unauthorized';

export interface ApiResponse<T> {
  success: boolean;
  message: string;
  data: T;
  timestamp: string;
}

export interface HealthStatus {
  status: string;
  service: string;
  timestamp: string;
}

export interface ActuatorHealth {
  status: string;
  components?: {
    db?: {
      status: string;
      details?: {
        database?: string;
        validationQuery?: string;
      };
    };
    [key: string]: unknown;
  };
}

export class ApiClientError extends Error {
  readonly status: number;

  constructor(message: string, status: number) {
    super(message);
    this.name = 'ApiClientError';
    this.status = status;
  }
}

export function getStoredAccessToken(): string | null {
  try {
    return localStorage.getItem(TOKEN_STORAGE_KEY);
  } catch {
    return null;
  }
}

export function setStoredAccessToken(token: string): void {
  try {
    localStorage.setItem(TOKEN_STORAGE_KEY, token);
  } catch {
    // ignore storage errors in constrained environments
  }
}

export function clearStoredAccessToken(): void {
  try {
    localStorage.removeItem(TOKEN_STORAGE_KEY);
  } catch {
    // ignore storage errors
  }
}

function notifyUnauthorized(): void {
  clearStoredAccessToken();
  if (typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent(AUTH_UNAUTHORIZED_EVENT));
  }
}

function getDefaultErrorForStatus(status: number, fallbackError: string): string {
  if (status === 401) {
    return 'Your session has expired or you are not authenticated.';
  }
  if (status === 403) {
    return 'You do not have permission to perform this action.';
  }
  if (status === 404) {
    return 'The requested resource was not found.';
  }
  if (status >= 500) {
    return 'A server error occurred. Please try again later.';
  }
  return fallbackError;
}

async function parseErrorAndThrow(
  res: Response,
  fallbackError: string,
  notifyOn401: boolean
): Promise<never> {
  if (res.status === 401 && notifyOn401) {
    notifyUnauthorized();
  }

  let body: Partial<ApiResponse<unknown>> | null = null;
  try {
    body = (await res.json()) as Partial<ApiResponse<unknown>>;
  } catch {
    // Non-JSON error response (e.g. reverse proxy HTML); never expose raw body
  }

  const serverMessage =
    res.status < 500 &&
    body &&
    typeof body.message === 'string' &&
    body.message.trim().length > 0
      ? body.message.trim()
      : null;

  const message = serverMessage ?? getDefaultErrorForStatus(res.status, fallbackError);
  throw new ApiClientError(message, res.status);
}

export async function apiRequest<T>(
  path: string,
  options: RequestInit = {},
  fallbackError = 'Request failed'
): Promise<T> {
  const token = getStoredAccessToken();
  const headers: Record<string, string> = {
    ...(options.body ? { 'Content-Type': 'application/json' } : {}),
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...((options.headers as Record<string, string>) ?? {}),
  };

  let res: Response;
  try {
    res = await fetch(`${API_BASE_URL}${path}`, {
      ...options,
      headers,
    });
  } catch {
    throw new ApiClientError('Unable to reach the server. Please check your connection and try again.', 0);
  }

  if (!res.ok) {
    return parseErrorAndThrow(res, fallbackError, true);
  }

  try {
    const body = (await res.json()) as ApiResponse<T>;
    if (body && 'data' in body) {
      return body.data;
    }
  } catch {
    // invalid JSON payload on 2xx
  }

  throw new ApiClientError(fallbackError, res.status);
}

export async function apiRequestVoid(
  path: string,
  options: RequestInit = {},
  fallbackError = 'Request failed'
): Promise<void> {
  const token = getStoredAccessToken();
  const headers: Record<string, string> = {
    ...(options.body ? { 'Content-Type': 'application/json' } : {}),
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
    ...((options.headers as Record<string, string>) ?? {}),
  };

  let res: Response;
  try {
    res = await fetch(`${API_BASE_URL}${path}`, {
      ...options,
      headers,
    });
  } catch {
    throw new ApiClientError('Unable to reach the server. Please check your connection and try again.', 0);
  }

  if (!res.ok) {
    return parseErrorAndThrow(res, fallbackError, true);
  }
}

/**
 * Check backend health — used by the diagnostics / status badge.
 */
export async function checkHealth(): Promise<ApiResponse<HealthStatus>> {
  let response: Response;
  try {
    response = await fetch(`${API_BASE_URL}/health`);
  } catch {
    throw new ApiClientError('Backend service unreachable.', 0);
  }
  if (!response.ok) {
    throw new ApiClientError(`Backend service unavailable (${response.status}).`, response.status);
  }
  return response.json() as Promise<ApiResponse<HealthStatus>>;
}

/**
 * Check actuator health for component-level verification (e.g. database connectivity).
 */
export async function checkActuatorHealth(): Promise<ActuatorHealth> {
  const token = getStoredAccessToken();

  let response: Response;
  try {
    response = await fetch('/actuator/health', {
      headers: token ? { Authorization: `Bearer ${token}` } : undefined,
    });
  } catch {
    throw new ApiClientError('Actuator health endpoint unreachable.', 0);
  }
  if (!response.ok) {
    throw new ApiClientError(`Actuator health check unavailable (${response.status}).`, response.status);
  }
  return response.json() as Promise<ActuatorHealth>;
}

export { API_BASE_URL };

