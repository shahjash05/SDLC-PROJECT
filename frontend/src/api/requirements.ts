import { apiRequest, apiRequestVoid } from './client';
import type {
  StorySummary,
  StoryDetail,
  CreateStoryPayload,
  UpdateStoryPayload,
  StoryStatus,
  TaskItem,
  CreateTaskPayload,
  UpdateTaskPayload,
} from '../types/entities';

export async function getStories(
  projectId: string,
  params?: { sprintId?: string; backlogOnly?: boolean; status?: string }
): Promise<StorySummary[]> {
  const query = new URLSearchParams();
  if (params?.sprintId) query.set('sprintId', params.sprintId);
  if (params?.backlogOnly) query.set('backlogOnly', 'true');
  if (params?.status) query.set('status', params.status);

  const qs = query.toString() ? `?${query.toString()}` : '';
  return apiRequest<StorySummary[]>(
    `/projects/${projectId}/stories${qs}`,
    {},
    'Failed to fetch user stories'
  );
}

export const getProjectStories = getStories;

export async function getStory(id: string): Promise<StoryDetail> {
  return apiRequest<StoryDetail>(`/stories/${id}`, {}, 'Failed to fetch story details');
}

export async function createStory(
  projectId: string,
  payload: CreateStoryPayload
): Promise<StoryDetail> {
  return apiRequest<StoryDetail>(
    `/projects/${projectId}/stories`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create user story'
  );
}

export async function updateStory(
  id: string,
  payload: UpdateStoryPayload
): Promise<StoryDetail> {
  return apiRequest<StoryDetail>(
    `/stories/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update user story'
  );
}

export async function updateStoryStatus(
  id: string,
  status: StoryStatus
): Promise<StorySummary> {
  return apiRequest<StorySummary>(
    `/stories/${id}/status`,
    { method: 'PATCH', body: JSON.stringify({ status }) },
    'Failed to update story status'
  );
}

export async function deleteStory(id: string): Promise<void> {
  return apiRequestVoid(`/stories/${id}`, { method: 'DELETE' }, 'Failed to delete user story');
}

// --- Subtasks ---

export async function getTasks(storyId: string): Promise<TaskItem[]> {
  return apiRequest<TaskItem[]>(`/stories/${storyId}/tasks`, {}, 'Failed to fetch tasks');
}

export async function createTask(
  storyId: string,
  payload: CreateTaskPayload
): Promise<TaskItem> {
  return apiRequest<TaskItem>(
    `/stories/${storyId}/tasks`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create task'
  );
}

export async function updateTask(
  id: string,
  payload: UpdateTaskPayload
): Promise<TaskItem> {
  return apiRequest<TaskItem>(
    `/tasks/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update task'
  );
}

export async function deleteTask(id: string): Promise<void> {
  return apiRequestVoid(`/tasks/${id}`, { method: 'DELETE' }, 'Failed to delete task');
}
