import { apiRequest, apiRequestVoid } from './client';
import type {
  SprintSummary,
  SprintDetail,
  CreateSprintPayload,
  UpdateSprintPayload,
} from '../types/entities';

export async function getSprints(projectId: string): Promise<SprintSummary[]> {
  return apiRequest<SprintSummary[]>(`/projects/${projectId}/sprints`, {}, 'Failed to fetch sprints');
}

export async function getSprint(id: string): Promise<SprintDetail> {
  return apiRequest<SprintDetail>(`/sprints/${id}`, {}, 'Failed to fetch sprint details');
}

export async function createSprint(
  projectId: string,
  payload: CreateSprintPayload
): Promise<SprintDetail> {
  return apiRequest<SprintDetail>(
    `/projects/${projectId}/sprints`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create sprint'
  );
}

export async function updateSprint(
  id: string,
  payload: UpdateSprintPayload
): Promise<SprintDetail> {
  return apiRequest<SprintDetail>(
    `/sprints/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update sprint'
  );
}

export async function deleteSprint(id: string): Promise<void> {
  return apiRequestVoid(`/sprints/${id}`, { method: 'DELETE' }, 'Failed to delete sprint');
}
