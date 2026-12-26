import { apiRequest, apiRequestVoid } from './client';
import type {
  OrganizationSummary,
  OrganizationDetail,
  CreateOrganizationPayload,
  UpdateOrganizationPayload,
  AddOrgMemberPayload,
  OrgMember,
} from '../types/entities';

export async function getOrganizations(): Promise<OrganizationSummary[]> {
  return apiRequest<OrganizationSummary[]>('/organizations', {}, 'Failed to fetch organizations');
}

export async function getOrganization(id: string): Promise<OrganizationDetail> {
  return apiRequest<OrganizationDetail>(`/organizations/${id}`, {}, 'Failed to fetch organization details');
}

export async function createOrganization(payload: CreateOrganizationPayload): Promise<OrganizationDetail> {
  return apiRequest<OrganizationDetail>(
    '/organizations',
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create organization'
  );
}

export async function updateOrganization(
  id: string,
  payload: UpdateOrganizationPayload
): Promise<OrganizationDetail> {
  return apiRequest<OrganizationDetail>(
    `/organizations/${id}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update organization'
  );
}

export async function deleteOrganization(id: string): Promise<void> {
  return apiRequestVoid(`/organizations/${id}`, { method: 'DELETE' }, 'Failed to delete organization');
}

export async function addOrgMember(
  orgId: string,
  payload: AddOrgMemberPayload
): Promise<OrgMember> {
  return apiRequest<OrgMember>(
    `/organizations/${orgId}/members`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to add member to organization'
  );
}

export async function removeOrgMember(orgId: string, userId: string): Promise<void> {
  return apiRequestVoid(
    `/organizations/${orgId}/members/${userId}`,
    { method: 'DELETE' },
    'Failed to remove member from organization'
  );
}
