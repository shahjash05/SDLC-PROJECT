import { apiRequest, apiRequestVoid } from './client';
import type {
  TeamSummary,
  TeamDetail,
  CreateTeamPayload,
  UpdateTeamPayload,
  AddTeamMemberPayload,
  TeamMember,
} from '../types/entities';

export async function getTeams(orgId: string): Promise<TeamSummary[]> {
  return apiRequest<TeamSummary[]>(`/organizations/${orgId}/teams`, {}, 'Failed to fetch teams');
}

export async function getTeam(id: string): Promise<TeamDetail> {
  return apiRequest<TeamDetail>(`/teams/${id}`, {}, 'Failed to fetch team details');
}

export async function createTeam(orgId: string, payload: CreateTeamPayload): Promise<TeamDetail> {
  return apiRequest<TeamDetail>(
    `/organizations/${orgId}/teams`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create team'
  );
}

export async function updateTeam(id: string, payload: UpdateTeamPayload): Promise<TeamDetail> {
  return apiRequest<TeamDetail>(
    `/teams/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update team'
  );
}

export async function deleteTeam(id: string): Promise<void> {
  return apiRequestVoid(`/teams/${id}`, { method: 'DELETE' }, 'Failed to delete team');
}

export async function addTeamMember(teamId: string, payload: AddTeamMemberPayload): Promise<TeamMember> {
  return apiRequest<TeamMember>(
    `/teams/${teamId}/members`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to add member to team'
  );
}

export async function removeTeamMember(teamId: string, userId: string): Promise<void> {
  return apiRequestVoid(
    `/teams/${teamId}/members/${userId}`,
    { method: 'DELETE' },
    'Failed to remove member from team'
  );
}
