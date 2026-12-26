import { apiRequest, apiRequestVoid } from './client';
import type {
  DocumentSummary,
  DocumentDetail,
  DocumentVersion,
  DocumentType,
  CreateDocumentPayload,
  UpdateDocumentPayload,
  UpdateDocumentStatusPayload,
} from '../types/entities';

export async function getDocumentsForProject(
  projectId: string,
  type?: DocumentType
): Promise<DocumentSummary[]> {
  const query = type ? `?type=${encodeURIComponent(type)}` : '';
  return apiRequest<DocumentSummary[]>(
    `/projects/${projectId}/documents${query}`,
    {},
    'Failed to fetch documents'
  );
}

export const getProjectDocuments = getDocumentsForProject;

export async function getDocumentById(documentId: string): Promise<DocumentDetail> {
  return apiRequest<DocumentDetail>(`/documents/${documentId}`, {}, 'Failed to fetch document');
}

export async function createDocument(
  projectId: string,
  payload: CreateDocumentPayload
): Promise<DocumentDetail> {
  return apiRequest<DocumentDetail>(
    `/projects/${projectId}/documents`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create document'
  );
}

export async function updateDocument(
  documentId: string,
  payload: UpdateDocumentPayload
): Promise<DocumentDetail> {
  return apiRequest<DocumentDetail>(
    `/documents/${documentId}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update document'
  );
}

export async function updateDocumentStatus(
  documentId: string,
  payload: UpdateDocumentStatusPayload
): Promise<DocumentSummary> {
  return apiRequest<DocumentSummary>(
    `/documents/${documentId}/status`,
    { method: 'PATCH', body: JSON.stringify(payload) },
    'Failed to update document status'
  );
}

export async function getDocumentVersions(documentId: string): Promise<DocumentVersion[]> {
  return apiRequest<DocumentVersion[]>(
    `/documents/${documentId}/versions`,
    {},
    'Failed to fetch document versions'
  );
}

export async function deleteDocument(documentId: string): Promise<void> {
  return apiRequestVoid(`/documents/${documentId}`, { method: 'DELETE' }, 'Failed to delete document');
}
