import { apiRequest, apiRequestVoid } from './client';
import type {
  ProjectSummary,
  ProjectDetail,
  CreateProjectPayload,
  UpdateProjectPayload,
} from '../types/entities';

export async function getAllProjects(): Promise<ProjectSummary[]> {
  return apiRequest<ProjectSummary[]>('/projects', {}, 'Failed to fetch projects');
}

export async function getProjectsForOrganization(orgId: string): Promise<ProjectSummary[]> {
  return apiRequest<ProjectSummary[]>(
    `/organizations/${orgId}/projects`,
    {},
    'Failed to fetch organization projects'
  );
}

export async function getProject(id: string): Promise<ProjectDetail> {
  return apiRequest<ProjectDetail>(`/projects/${id}`, {}, 'Failed to fetch project details');
}

export async function createProject(
  orgId: string,
  payload: CreateProjectPayload
): Promise<ProjectDetail> {
  return apiRequest<ProjectDetail>(
    `/organizations/${orgId}/projects`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create project'
  );
}

export async function updateProject(
  id: string,
  payload: UpdateProjectPayload
): Promise<ProjectDetail> {
  return apiRequest<ProjectDetail>(
    `/projects/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update project'
  );
}

export async function deleteProject(id: string): Promise<void> {
  return apiRequestVoid(`/projects/${id}`, { method: 'DELETE' }, 'Failed to delete project');
}
