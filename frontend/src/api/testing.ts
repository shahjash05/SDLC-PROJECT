import { apiRequest, apiRequestVoid } from './client';
import type {
  TestSuite,
  TestCaseSummary,
  TestCaseDetail,
  CreateTestSuitePayload,
  UpdateTestSuitePayload,
  CreateTestCasePayload,
  UpdateTestCasePayload,
  UpdateTestCaseStatusPayload,
  TestCaseStatus,
  TestPriority,
  DefectSummary,
  DefectDetail,
  CreateDefectPayload,
  UpdateDefectPayload,
  ProjectDefectSummary,
  DefectStatus,
  ProjectTraceabilityMatrix,
  LinkTestCasePayload,
  ReleaseReadinessSummary,
  ExecuteTestCasePayload,
  TestExecution,
  ProjectExecutionSummary,
} from '../types/entities';

// ==========================================
// Test Suites API
// ==========================================

export async function getTestSuites(projectId: string): Promise<TestSuite[]> {
  return apiRequest<TestSuite[]>(
    `/projects/${projectId}/test-suites`,
    {},
    'Failed to fetch test suites'
  );
}

export async function getTestSuiteById(suiteId: string): Promise<TestSuite> {
  return apiRequest<TestSuite>(`/test-suites/${suiteId}`, {}, 'Failed to fetch test suite');
}

export async function createTestSuite(
  projectId: string,
  payload: CreateTestSuitePayload
): Promise<TestSuite> {
  return apiRequest<TestSuite>(
    `/projects/${projectId}/test-suites`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create test suite'
  );
}

export async function updateTestSuite(
  suiteId: string,
  payload: UpdateTestSuitePayload
): Promise<TestSuite> {
  return apiRequest<TestSuite>(
    `/test-suites/${suiteId}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update test suite'
  );
}

export async function deleteTestSuite(suiteId: string): Promise<void> {
  return apiRequestVoid(`/test-suites/${suiteId}`, { method: 'DELETE' }, 'Failed to delete test suite');
}

// ==========================================
// Test Cases API
// ==========================================

export async function getTestCases(
  projectId: string,
  filters?: {
    suiteId?: string;
    status?: TestCaseStatus;
    priority?: TestPriority;
  }
): Promise<TestCaseSummary[]> {
  const params = new URLSearchParams();
  if (filters?.suiteId) params.append('suiteId', filters.suiteId);
  if (filters?.status) params.append('status', filters.status);
  if (filters?.priority) params.append('priority', filters.priority);

  const qs = params.toString() ? `?${params.toString()}` : '';
  return apiRequest<TestCaseSummary[]>(
    `/projects/${projectId}/test-cases${qs}`,
    {},
    'Failed to fetch test cases'
  );
}

export async function getTestCaseById(caseId: string): Promise<TestCaseDetail> {
  return apiRequest<TestCaseDetail>(`/test-cases/${caseId}`, {}, 'Failed to fetch test case');
}

export async function createTestCase(
  projectId: string,
  payload: CreateTestCasePayload
): Promise<TestCaseDetail> {
  return apiRequest<TestCaseDetail>(
    `/projects/${projectId}/test-cases`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create test case'
  );
}

export async function updateTestCase(
  caseId: string,
  payload: UpdateTestCasePayload
): Promise<TestCaseDetail> {
  return apiRequest<TestCaseDetail>(
    `/test-cases/${caseId}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update test case'
  );
}

export async function updateTestCaseStatus(
  caseId: string,
  payload: UpdateTestCaseStatusPayload
): Promise<TestCaseSummary> {
  return apiRequest<TestCaseSummary>(
    `/test-cases/${caseId}/status`,
    { method: 'PATCH', body: JSON.stringify(payload) },
    'Failed to update test case status'
  );
}

export async function deleteTestCase(caseId: string): Promise<void> {
  return apiRequestVoid(`/test-cases/${caseId}`, { method: 'DELETE' }, 'Failed to delete test case');
}

// ==========================================
// Test Execution & History API (Phase 5, Step 2)
// ==========================================

export async function executeTestCase(
  caseId: string,
  payload: ExecuteTestCasePayload
): Promise<TestExecution> {
  return apiRequest<TestExecution>(
    `/test-cases/${caseId}/executions`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to record test execution'
  );
}

export async function getTestCaseExecutions(caseId: string): Promise<TestExecution[]> {
  return apiRequest<TestExecution[]>(
    `/test-cases/${caseId}/executions`,
    {},
    'Failed to fetch test execution history'
  );
}

export async function getProjectExecutionSummary(
  projectId: string
): Promise<ProjectExecutionSummary> {
  return apiRequest<ProjectExecutionSummary>(
    `/projects/${projectId}/test-execution-summary`,
    {},
    'Failed to fetch project execution summary'
  );
}

export async function getProjectExecutions(projectId: string): Promise<TestExecution[]> {
  return apiRequest<TestExecution[]>(
    `/projects/${projectId}/test-executions`,
    {},
    'Failed to fetch project executions'
  );
}

// ============================================================================
// Phase 5, Step 3: Defect Tracking & Bug Management API
// ============================================================================

export async function getProjectDefects(
  projectId: string,
  filters?: { status?: string; severity?: string; priority?: string; assigneeId?: string }
): Promise<DefectSummary[]> {
  const params = new URLSearchParams();
  if (filters?.status && filters.status !== 'ALL') params.append('status', filters.status);
  if (filters?.severity && filters.severity !== 'ALL') params.append('severity', filters.severity);
  if (filters?.priority && filters.priority !== 'ALL') params.append('priority', filters.priority);
  if (filters?.assigneeId && filters.assigneeId !== 'ALL') params.append('assigneeId', filters.assigneeId);

  const query = params.toString() ? `?${params.toString()}` : '';
  return apiRequest<DefectSummary[]>(
    `/projects/${projectId}/defects${query}`,
    {},
    'Failed to fetch project defects'
  );
}

export async function getProjectDefectSummary(
  projectId: string
): Promise<ProjectDefectSummary> {
  return apiRequest<ProjectDefectSummary>(
    `/projects/${projectId}/defect-summary`,
    {},
    'Failed to fetch project defect summary'
  );
}

export async function getDefectById(defectId: string): Promise<DefectDetail> {
  return apiRequest<DefectDetail>(`/defects/${defectId}`, {}, 'Failed to fetch defect details');
}

export async function getTestCaseDefects(testCaseId: string): Promise<DefectSummary[]> {
  return apiRequest<DefectSummary[]>(
    `/test-cases/${testCaseId}/defects`,
    {},
    'Failed to fetch defects for test case'
  );
}

export async function createDefect(
  projectId: string,
  payload: CreateDefectPayload
): Promise<DefectDetail> {
  return apiRequest<DefectDetail>(
    `/projects/${projectId}/defects`,
    { method: 'POST', body: JSON.stringify(payload) },
    'Failed to create defect'
  );
}

export async function updateDefect(
  defectId: string,
  payload: UpdateDefectPayload
): Promise<DefectDetail> {
  return apiRequest<DefectDetail>(
    `/defects/${defectId}`,
    { method: 'PUT', body: JSON.stringify(payload) },
    'Failed to update defect'
  );
}

export async function assignDefect(
  defectId: string,
  assigneeId: string | null
): Promise<DefectDetail> {
  return apiRequest<DefectDetail>(
    `/defects/${defectId}/assign`,
    { method: 'PATCH', body: JSON.stringify({ assigneeId }) },
    'Failed to assign defect'
  );
}

export async function updateDefectStatus(
  defectId: string,
  status: DefectStatus
): Promise<DefectDetail> {
  return apiRequest<DefectDetail>(
    `/defects/${defectId}/status`,
    { method: 'PATCH', body: JSON.stringify({ status }) },
    'Failed to update defect status'
  );
}

export async function deleteDefect(defectId: string): Promise<void> {
  return apiRequestVoid(`/defects/${defectId}`, { method: 'DELETE' }, 'Failed to delete defect');
}

// ============================================================================
// Phase 5, Step 4: Requirements & Testing Traceability API
// ============================================================================

export async function getProjectTraceability(
  projectId: string
): Promise<ProjectTraceabilityMatrix> {
  return apiRequest<ProjectTraceabilityMatrix>(
    `/projects/${projectId}/traceability`,
    {},
    'Failed to fetch project requirements & testing traceability matrix'
  );
}

export async function linkTestCase(
  caseId: string,
  payload: LinkTestCasePayload
): Promise<TestCaseDetail> {
  return apiRequest<TestCaseDetail>(
    `/test-cases/${caseId}/link`,
    { method: 'PATCH', body: JSON.stringify(payload) },
    'Failed to update test case requirement link'
  );
}

// ============================================================================
// Phase 5, Step 5: Release Readiness & Quality Gates API
// ============================================================================

export async function getProjectReleaseReadiness(
  projectId: string
): Promise<ReleaseReadinessSummary> {
  return apiRequest<ReleaseReadinessSummary>(
    `/projects/${projectId}/release-readiness`,
    {},
    'Failed to fetch project release readiness evaluation'
  );
}


