package com.sdlc.platform.concurrency;

import com.sdlc.platform.auth.dto.RegisterRequest;
import com.sdlc.platform.auth.model.Role;
import com.sdlc.platform.auth.model.RoleName;
import com.sdlc.platform.auth.model.User;
import com.sdlc.platform.auth.repository.RoleRepository;
import com.sdlc.platform.auth.repository.UserRepository;
import com.sdlc.platform.auth.service.AuthService;
import com.sdlc.platform.document.dto.CreateDocumentRequest;
import com.sdlc.platform.document.dto.DocumentDetailDto;
import com.sdlc.platform.document.dto.UpdateDocumentRequest;
import com.sdlc.platform.document.model.DiagramSyntax;
import com.sdlc.platform.document.model.Document;
import com.sdlc.platform.document.model.DocumentStatus;
import com.sdlc.platform.document.model.DocumentType;
import com.sdlc.platform.document.repository.DocumentRepository;
import com.sdlc.platform.document.repository.DocumentVersionRepository;
import com.sdlc.platform.document.service.DocumentService;
import com.sdlc.platform.organization.model.OrgMemberRole;
import com.sdlc.platform.organization.model.Organization;
import com.sdlc.platform.organization.model.OrganizationMember;
import com.sdlc.platform.organization.repository.OrganizationMemberRepository;
import com.sdlc.platform.organization.repository.OrganizationRepository;
import com.sdlc.platform.organization.service.OrganizationService;
import com.sdlc.platform.project.model.Project;
import com.sdlc.platform.project.repository.ProjectRepository;
import com.sdlc.platform.requirement.dto.CreateStoryRequest;
import com.sdlc.platform.requirement.dto.StoryDetailDto;
import com.sdlc.platform.requirement.dto.UpdateStoryRequest;
import com.sdlc.platform.requirement.model.StoryPriority;
import com.sdlc.platform.requirement.model.StoryStatus;
import com.sdlc.platform.requirement.service.RequirementService;
import com.sdlc.platform.security.UserPrincipal;
import com.sdlc.platform.team.dto.CreateTeamRequest;
import com.sdlc.platform.team.dto.TeamDetailDto;
import com.sdlc.platform.team.repository.TeamMemberRepository;
import com.sdlc.platform.team.repository.TeamRepository;
import com.sdlc.platform.team.service.TeamService;
import com.sdlc.platform.testing.dto.*;
import com.sdlc.platform.testing.model.*;
import com.sdlc.platform.testing.repository.DefectRepository;
import com.sdlc.platform.testing.repository.TestCaseRepository;
import com.sdlc.platform.testing.repository.TestExecutionRepository;
import com.sdlc.platform.testing.service.TestingService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataAccessException;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.orm.ObjectOptimisticLockingFailureException;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.support.TransactionTemplate;

import java.util.*;
import java.util.concurrent.*;
import java.util.concurrent.atomic.AtomicInteger;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Multi-threaded PostgreSQL 16 integration tests verifying concurrency safety,
 * optimistic/pessimistic locking, database constraints, and transaction rollback atomicity.
 */
@SpringBootTest
@ActiveProfiles("dev")
class PostgresConcurrencyAndIntegrityIntegrationTest {

    @Autowired private PlatformTransactionManager transactionManager;
    @Autowired private JdbcTemplate jdbcTemplate;
    @Autowired private RoleRepository roleRepository;
    @Autowired private UserRepository userRepository;
    @Autowired private OrganizationRepository organizationRepository;
    @Autowired private OrganizationMemberRepository organizationMemberRepository;
    @Autowired private TeamRepository teamRepository;
    @Autowired private TeamMemberRepository teamMemberRepository;
    @Autowired private ProjectRepository projectRepository;
    @Autowired private DocumentRepository documentRepository;
    @Autowired private DocumentVersionRepository documentVersionRepository;
    @Autowired private TestCaseRepository testCaseRepository;
    @Autowired private TestExecutionRepository testExecutionRepository;
    @Autowired private DefectRepository defectRepository;

    @Autowired private AuthService authService;
    @Autowired private OrganizationService organizationService;
    @Autowired private TeamService teamService;
    @Autowired private RequirementService requirementService;
    @Autowired private DocumentService documentService;
    @Autowired private TestingService testingService;

    private final List<UUID> createdOrgIds = Collections.synchronizedList(new ArrayList<>());
    private final List<UUID> createdUserIds = Collections.synchronizedList(new ArrayList<>());

    @AfterEach
    void cleanup() {
        TransactionTemplate tx = new TransactionTemplate(transactionManager);
        tx.executeWithoutResult(status -> {
            for (UUID orgId : createdOrgIds) {
                if (organizationRepository.existsById(orgId)) {
                    projectRepository.deleteAll(projectRepository.findByOrganizationIdOrderByCreatedAtDesc(orgId));
                    projectRepository.flush();
                    var teams = teamRepository.findByOrganizationIdOrderByCreatedAtDesc(orgId);
                    for (var team : teams) {
                        teamMemberRepository.deleteAll(teamMemberRepository.findByTeamId(team.getId()));
                    }
                    teamMemberRepository.flush();
                    teamRepository.deleteAll(teams);
                    teamRepository.flush();
                    organizationMemberRepository.deleteAll(organizationMemberRepository.findByOrganizationId(orgId));
                    organizationMemberRepository.flush();
                    organizationRepository.deleteById(orgId);
                    organizationRepository.flush();
                }
            }
            for (UUID userId : createdUserIds) {
                userRepository.findById(userId).ifPresent(userRepository::delete);
            }
        });
        createdOrgIds.clear();
        createdUserIds.clear();
    }

    private record Fixture(User owner, User member, Organization org, Project project) {}

    private Fixture createFixture(String prefix) {
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        TransactionTemplate tx = new TransactionTemplate(transactionManager);
        return tx.execute(status -> {
            Role devRole = roleRepository.findByName(RoleName.ROLE_DEVELOPER)
                    .orElseGet(() -> roleRepository.save(new Role(RoleName.ROLE_DEVELOPER, "Developer")));

            User owner = new User(prefix + "_owner_" + suffix + "@test.com", prefix + "_owner_" + suffix, "hash", "Owner");
            owner.addRole(devRole);
            owner = userRepository.save(owner);
            createdUserIds.add(owner.getId());

            User member = new User(prefix + "_member_" + suffix + "@test.com", prefix + "_member_" + suffix, "hash", "Member");
            member.addRole(devRole);
            member = userRepository.save(member);
            createdUserIds.add(member.getId());

            Organization org = organizationRepository.save(
                    new Organization("Concurrency Org " + suffix, "conc-org-" + suffix, "Concurrency test", owner));
            createdOrgIds.add(org.getId());
            organizationMemberRepository.save(new OrganizationMember(org, owner, OrgMemberRole.OWNER));
            organizationMemberRepository.save(new OrganizationMember(org, member, OrgMemberRole.MEMBER));

            String key = ("C" + suffix.substring(0, 5)).toUpperCase();
            Project project = projectRepository.save(
                    new Project(org, null, "Concurrency Project " + suffix, key, "Desc", owner));
            return new Fixture(owner, member, org, project);
        });
    }

    @Test
    void simultaneousCreation_producesStrictlyUniqueSequentialStoryCaseAndDefectNumbers() throws Exception {
        Fixture f = createFixture("seq");
        UserPrincipal ownerPrincipal = UserPrincipal.create(f.owner());
        int threads = 6;
        ExecutorService executor = Executors.newFixedThreadPool(threads);
        CountDownLatch ready = new CountDownLatch(threads);
        CountDownLatch start = new CountDownLatch(1);

        try {
            // 1. Concurrent User Story creation
            List<Future<StoryDetailDto>> storyFutures = new ArrayList<>();
            for (int i = 0; i < threads; i++) {
                final int idx = i;
                storyFutures.add(executor.submit(() -> {
                    ready.countDown();
                    start.await();
                    return requirementService.createStory(
                            f.project().getId(),
                            new CreateStoryRequest("Concurrent Story " + idx, "Desc", "AC", StoryPriority.MEDIUM, 3, null, null),
                            ownerPrincipal);
                }));
            }
            assertTrue(ready.await(10, TimeUnit.SECONDS));
            start.countDown();

            Set<Integer> storyNumbers = new HashSet<>();
            for (Future<StoryDetailDto> future : storyFutures) {
                storyNumbers.add(future.get(15, TimeUnit.SECONDS).storyNumber());
            }
            assertEquals(Set.of(1, 2, 3, 4, 5, 6), storyNumbers);

            // 2. Concurrent Test Case creation
            CountDownLatch tcReady = new CountDownLatch(threads);
            CountDownLatch tcStart = new CountDownLatch(1);
            List<Future<TestCaseDetailDto>> tcFutures = new ArrayList<>();
            for (int i = 0; i < threads; i++) {
                final int idx = i;
                tcFutures.add(executor.submit(() -> {
                    tcReady.countDown();
                    tcStart.await();
                    return testingService.createTestCase(
                            f.project().getId(),
                            new CreateTestCaseRequest("Concurrent TC " + idx, "desc", "pre", "steps", "exp",
                                    TestPriority.HIGH, TestCaseStatus.ACTIVE, null),
                            ownerPrincipal);
                }));
            }
            assertTrue(tcReady.await(10, TimeUnit.SECONDS));
            tcStart.countDown();

            Set<Integer> caseNumbers = new HashSet<>();
            for (Future<TestCaseDetailDto> future : tcFutures) {
                caseNumbers.add(future.get(15, TimeUnit.SECONDS).caseNumber());
            }
            assertEquals(Set.of(1, 2, 3, 4, 5, 6), caseNumbers);

            // 3. Concurrent Defect creation
            CountDownLatch defReady = new CountDownLatch(threads);
            CountDownLatch defStart = new CountDownLatch(1);
            List<Future<DefectDetailDto>> defFutures = new ArrayList<>();
            for (int i = 0; i < threads; i++) {
                final int idx = i;
                defFutures.add(executor.submit(() -> {
                    defReady.countDown();
                    defStart.await();
                    return testingService.createDefect(
                            f.project().getId(),
                            new CreateDefectRequest("Concurrent Bug " + idx, "desc", "steps", "exp", "act",
                                    DefectSeverity.MEDIUM, TestPriority.MEDIUM, DefectStatus.OPEN, null, null, null),
                            ownerPrincipal);
                }));
            }
            assertTrue(defReady.await(10, TimeUnit.SECONDS));
            defStart.countDown();

            Set<Integer> defectNumbers = new HashSet<>();
            for (Future<DefectDetailDto> future : defFutures) {
                defectNumbers.add(future.get(15, TimeUnit.SECONDS).defectNumber());
            }
            assertEquals(Set.of(1, 2, 3, 4, 5, 6), defectNumbers);
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void concurrentOverlappingUpdates_preventSilentLostUpdatesViaOptimisticLocking() throws Exception {
        Fixture f = createFixture("opt");
        UserPrincipal ownerPrincipal = UserPrincipal.create(f.owner());

        DocumentDetailDto doc = documentService.createDocument(
                f.project().getId(),
                new CreateDocumentRequest("Shared Spec", DocumentType.TECHNICAL_SPEC, "Initial", DiagramSyntax.MERMAID),
                ownerPrincipal);

        StoryDetailDto story = requirementService.createStory(
                f.project().getId(),
                new CreateStoryRequest("Shared Story", "Desc", "AC", StoryPriority.MEDIUM, 5, null, null),
                ownerPrincipal);

        DefectDetailDto defect = testingService.createDefect(
                f.project().getId(),
                new CreateDefectRequest("Shared Bug", "Desc", "Steps", "Exp", "Act",
                        DefectSeverity.HIGH, TestPriority.HIGH, DefectStatus.OPEN, null, null, null),
                ownerPrincipal);

        // 1. Overlapping DB-level optimistic lock test on Document across two real PostgreSQL transactions
        TransactionTemplate txNew = new TransactionTemplate(transactionManager);
        txNew.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);

        CountDownLatch bothLoaded = new CountDownLatch(2);
        CountDownLatch tx1Committed = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);

        try {
            Future<String> t1 = executor.submit(() -> txNew.execute(status -> {
                Document d = documentRepository.findById(doc.id()).orElseThrow();
                bothLoaded.countDown();
                try {
                    assertTrue(bothLoaded.await(10, TimeUnit.SECONDS));
                } catch (InterruptedException e) {
                    throw new RuntimeException(e);
                }
                d.setTitle("Thread 1 Title");
                d.setContent("Thread 1 Content");
                d.setCurrentVersion(2);
                documentRepository.saveAndFlush(d);
                return "COMMITTED_1";
            }));

            Future<String> t2 = executor.submit(() -> {
                try {
                    return txNew.execute(status -> {
                        Document d = documentRepository.findById(doc.id()).orElseThrow();
                        bothLoaded.countDown();
                        try {
                            assertTrue(bothLoaded.await(10, TimeUnit.SECONDS));
                            assertTrue(tx1Committed.await(10, TimeUnit.SECONDS));
                        } catch (InterruptedException e) {
                            throw new RuntimeException(e);
                        }
                        d.setTitle("Thread 2 Stale Overwrite");
                        d.setContent("Thread 2 Stale Content");
                        d.setCurrentVersion(2);
                        documentRepository.saveAndFlush(d);
                        return "COMMITTED_2";
                    });
                } catch (ObjectOptimisticLockingFailureException expected) {
                    return "CONFLICT_DETECTED";
                }
            });

            assertEquals("COMMITTED_1", t1.get(15, TimeUnit.SECONDS));
            tx1Committed.countDown();
            assertEquals("CONFLICT_DETECTED", t2.get(15, TimeUnit.SECONDS));

            Document latestDoc = documentRepository.findById(doc.id()).orElseThrow();
            assertEquals("Thread 1 Title", latestDoc.getTitle());
            assertEquals("Thread 1 Content", latestDoc.getContent());
            assertEquals(1L, latestDoc.getVersion());

            // 2. Cross-request stale version rejection on Story and Defect
            StoryDetailDto updatedStory = requirementService.updateStory(
                    story.id(),
                    new UpdateStoryRequest("Updated Story", "Desc", "AC", StoryStatus.IN_PROGRESS, StoryPriority.HIGH, 8, null, null, story.version()),
                    ownerPrincipal);
            assertEquals(story.version() + 1, updatedStory.version());

            assertThrows(ObjectOptimisticLockingFailureException.class, () ->
                    requirementService.updateStory(
                            story.id(),
                            new UpdateStoryRequest("Stale Overwrite", "Desc", "AC", StoryStatus.DONE, StoryPriority.LOW, 1, null, null, story.version()),
                            ownerPrincipal));

            DefectDetailDto resolvedDefect = testingService.updateDefect(
                    defect.id(),
                    new UpdateDefectRequest("Resolved Bug", "Desc", "Steps", "Exp", "Act",
                            DefectSeverity.HIGH, TestPriority.HIGH, DefectStatus.RESOLVED, null, null, null, defect.version()),
                    ownerPrincipal);
            assertEquals(defect.version() + 1, resolvedDefect.version());

            assertThrows(ObjectOptimisticLockingFailureException.class, () ->
                    testingService.updateDefect(
                            defect.id(),
                            new UpdateDefectRequest("Stale Reopen", "Desc", "Steps", "Exp", "Act",
                                    DefectSeverity.LOW, TestPriority.LOW, DefectStatus.OPEN, null, null, null, defect.version()),
                            ownerPrincipal));
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void concurrentCaseInsensitiveRegistrationAndSameTitleDocuments_rejectDuplicatesViaPostgres() throws Exception {
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        String mixedEmail = "MixedCase_" + suffix + "@Example.com";
        String lowerEmail = mixedEmail.toLowerCase();
        String mixedUser = "UserCase_" + suffix;
        String lowerUser = mixedUser.toLowerCase();

        Fixture f = createFixture("dup");
        UserPrincipal ownerPrincipal = UserPrincipal.create(f.owner());

        ExecutorService executor = Executors.newFixedThreadPool(2);
        CountDownLatch ready = new CountDownLatch(2);
        CountDownLatch start = new CountDownLatch(1);
        AtomicInteger successes = new AtomicInteger();
        AtomicInteger conflicts = new AtomicInteger();

        try {
            List<Future<?>> regFutures = List.of(
                    executor.submit(() -> {
                        ready.countDown();
                        start.await();
                        try {
                            var auth = authService.register(new RegisterRequest(mixedEmail, mixedUser, "User One", "Password123!"));
                            createdUserIds.add(auth.user().id());
                            successes.incrementAndGet();
                        } catch (Exception ex) {
                            if (ex instanceof DataIntegrityViolationException
                                    || ex.getClass().getSimpleName().contains("DuplicateResourceException")) {
                                conflicts.incrementAndGet();
                            } else {
                                throw ex;
                            }
                        }
                        return null;
                    }),
                    executor.submit(() -> {
                        ready.countDown();
                        start.await();
                        try {
                            var auth = authService.register(new RegisterRequest(lowerEmail, lowerUser, "User Two", "Password123!"));
                            createdUserIds.add(auth.user().id());
                            successes.incrementAndGet();
                        } catch (Exception ex) {
                            if (ex instanceof DataIntegrityViolationException
                                    || ex.getClass().getSimpleName().contains("DuplicateResourceException")) {
                                conflicts.incrementAndGet();
                            } else {
                                throw ex;
                            }
                        }
                        return null;
                    })
            );
            assertTrue(ready.await(10, TimeUnit.SECONDS));
            start.countDown();
            for (Future<?> fut : regFutures) {
                fut.get(15, TimeUnit.SECONDS);
            }
            assertEquals(1, successes.get(), "Exactly one case-colliding registration should succeed");
            assertEquals(1, conflicts.get(), "Second concurrent registration must be rejected");

            // Concurrent case-colliding Document creation
            CountDownLatch docReady = new CountDownLatch(2);
            CountDownLatch docStart = new CountDownLatch(1);
            AtomicInteger docSuccess = new AtomicInteger();
            AtomicInteger docConflict = new AtomicInteger();

            List<Future<?>> docFutures = List.of(
                    executor.submit(() -> {
                        docReady.countDown();
                        docStart.await();
                        try {
                            documentService.createDocument(f.project().getId(),
                                    new CreateDocumentRequest("API Architecture", DocumentType.TECHNICAL_SPEC, "A", DiagramSyntax.MERMAID),
                                    ownerPrincipal);
                            docSuccess.incrementAndGet();
                        } catch (Exception ex) {
                            docConflict.incrementAndGet();
                        }
                        return null;
                    }),
                    executor.submit(() -> {
                        docReady.countDown();
                        docStart.await();
                        try {
                            documentService.createDocument(f.project().getId(),
                                    new CreateDocumentRequest("api architecture", DocumentType.TECHNICAL_SPEC, "B", DiagramSyntax.MERMAID),
                                    ownerPrincipal);
                            docSuccess.incrementAndGet();
                        } catch (Exception ex) {
                            docConflict.incrementAndGet();
                        }
                        return null;
                    })
            );
            assertTrue(docReady.await(10, TimeUnit.SECONDS));
            docStart.countDown();
            for (Future<?> fut : docFutures) {
                fut.get(15, TimeUnit.SECONDS);
            }
            assertEquals(1, docSuccess.get());
            assertEquals(1, docConflict.get());
        } finally {
            executor.shutdownNow();
        }
    }

    @Test
    void failedOperationRollsBackAndOrgRemovalCleansTeamsAndPreventsOrphanedZeroOwners() throws Exception {
        Fixture f = createFixture("tx");
        UserPrincipal ownerPrincipal = UserPrincipal.create(f.owner());
        UserPrincipal memberPrincipal = UserPrincipal.create(f.member());

        // 1. Failed ADR update rolls back document title, content, currentVersion, and versions cleanly
        DocumentDetailDto adr = documentService.createDocument(
                f.project().getId(),
                new CreateDocumentRequest("ADR-001", DocumentType.DECISION_RECORD, "Original Decision", null),
                ownerPrincipal);

        assertThrows(AccessDeniedException.class, () ->
                documentService.updateDocument(
                        adr.id(),
                        new UpdateDocumentRequest("Tampered ADR", DocumentType.DECISION_RECORD, "Tampered Content",
                                null, DocumentStatus.ACCEPTED, "Unauthorized accept", adr.version()),
                        memberPrincipal));

        Document persistedAdr = documentRepository.findById(adr.id()).orElseThrow();
        assertEquals("ADR-001", persistedAdr.getTitle());
        assertEquals("Original Decision", persistedAdr.getContent());
        assertEquals(1, persistedAdr.getCurrentVersion());
        assertEquals(DocumentStatus.DRAFT, persistedAdr.getStatus());
        assertEquals(1, documentVersionRepository.findByDocumentIdOrderByVersionNumberDesc(adr.id()).size());

        // 2. Concurrent TestCase execution rollback on optimistic conflict leaves no orphaned TestExecution
        TestCaseDetailDto tc = testingService.createTestCase(
                f.project().getId(),
                new CreateTestCaseRequest("Execution Rollback TC", "desc", "pre", "steps", "exp",
                        TestPriority.MEDIUM, TestCaseStatus.ACTIVE, null),
                ownerPrincipal);

        TransactionTemplate txNew = new TransactionTemplate(transactionManager);
        txNew.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
        CountDownLatch tcLoaded = new CountDownLatch(1);
        CountDownLatch otherCommitted = new CountDownLatch(1);
        ExecutorService executor = Executors.newFixedThreadPool(2);

        try {
            Future<String> execFuture = executor.submit(() -> {
                try {
                    return txNew.execute(status -> {
                        TestCase loaded = testCaseRepository.findById(tc.id()).orElseThrow();
                        tcLoaded.countDown();
                        try {
                            assertTrue(otherCommitted.await(10, TimeUnit.SECONDS));
                        } catch (InterruptedException e) {
                            throw new RuntimeException(e);
                        }
                        TestExecution exec = new TestExecution(loaded, loaded.getProject(), TestExecutionStatus.FAILED,
                                "Conflicting run", null, 150, f.owner());
                        testExecutionRepository.save(exec);
                        loaded.setStatus(TestCaseStatus.FAILED);
                        testCaseRepository.saveAndFlush(loaded);
                        return "COMMITTED";
                    });
                } catch (ObjectOptimisticLockingFailureException expected) {
                    return "ROLLED_BACK";
                }
            });

            assertTrue(tcLoaded.await(10, TimeUnit.SECONDS));
            testingService.executeTestCase(tc.id(), new ExecuteTestCaseRequest(TestExecutionStatus.PASSED, "First pass", null, 100), ownerPrincipal);
            otherCommitted.countDown();

            assertEquals("ROLLED_BACK", execFuture.get(15, TimeUnit.SECONDS));
            assertEquals(1, testExecutionRepository.findByTestCaseIdOrderByExecutedAtDesc(tc.id()).size());
            assertEquals(TestCaseStatus.PASSED, testCaseRepository.findById(tc.id()).orElseThrow().getStatus());
        } finally {
            executor.shutdownNow();
        }

        // 3. Removing org member removes stale TeamMember and clears Team.leader atomically
        TeamDetailDto team = teamService.createTeam(
                f.org().getId(),
                new CreateTeamRequest("Core Team", "Team desc", f.member().getId()),
                ownerPrincipal);
        assertEquals(f.member().getId(), team.leaderId());

        organizationService.removeMember(f.org().getId(), f.member().getId(), ownerPrincipal);
        assertFalse(teamMemberRepository.existsByTeamIdAndUserId(team.id(), f.member().getId()));
        assertNull(teamRepository.findById(team.id()).orElseThrow().getLeader());

        // Removed member can no longer act as team leader!
        assertThrows(AccessDeniedException.class, () ->
                teamService.deleteTeam(team.id(), memberPrincipal));

        // 4. Concurrent last-owner removal cannot leave organization with 0 owners
        TransactionTemplate tx = new TransactionTemplate(transactionManager);
        tx.executeWithoutResult(status -> {
            var org = organizationRepository.findById(f.org().getId()).orElseThrow();
            var secondOwner = userRepository.findById(f.member().getId()).orElseThrow();
            organizationMemberRepository.save(new OrganizationMember(org, secondOwner, OrgMemberRole.OWNER));
        });

        ExecutorService ownerExec = Executors.newFixedThreadPool(2);
        CountDownLatch rmReady = new CountDownLatch(2);
        CountDownLatch rmStart = new CountDownLatch(1);
        AtomicInteger rmSuccess = new AtomicInteger();
        AtomicInteger rmRejected = new AtomicInteger();

        try {
            List<Future<?>> rmFutures = List.of(
                    ownerExec.submit(() -> {
                        rmReady.countDown();
                        rmStart.await();
                        try {
                            organizationService.removeMember(f.org().getId(), f.member().getId(), ownerPrincipal);
                            rmSuccess.incrementAndGet();
                        } catch (Exception ex) {
                            rmRejected.incrementAndGet();
                        }
                        return null;
                    }),
                    ownerExec.submit(() -> {
                        rmReady.countDown();
                        rmStart.await();
                        try {
                            organizationService.removeMember(f.org().getId(), f.owner().getId(), memberPrincipal);
                            rmSuccess.incrementAndGet();
                        } catch (Exception ex) {
                            rmRejected.incrementAndGet();
                        }
                        return null;
                    })
            );
            assertTrue(rmReady.await(10, TimeUnit.SECONDS));
            rmStart.countDown();
            for (Future<?> fut : rmFutures) {
                fut.get(15, TimeUnit.SECONDS);
            }
            assertEquals(1, rmSuccess.get(), "Only one owner removal should succeed");
            assertEquals(1, rmRejected.get(), "Second removal must be rejected so org always keeps >= 1 owner");
            long remainingOwners = organizationMemberRepository.findByOrganizationId(f.org().getId()).stream()
                    .filter(m -> m.getRole() == OrgMemberRole.OWNER)
                    .count();
            assertEquals(1, remainingOwners);
        } finally {
            ownerExec.shutdownNow();
        }
    }

    @Test
    void postgresCheckConstraints_enforceInvalidRangesIndependentlyOfAppValidation() {
        Fixture f = createFixture("chk");

        TransactionTemplate tx = new TransactionTemplate(transactionManager);
        assertThrows(DataAccessException.class, () -> tx.executeWithoutResult(status ->
                jdbcTemplate.update(
                        "INSERT INTO sprints (project_id, name, start_date, end_date) VALUES (?, 'Bad DB Sprint', '2026-07-10', '2026-07-01')",
                        f.project().getId())));

        TransactionTemplate tx2 = new TransactionTemplate(transactionManager);
        assertThrows(DataAccessException.class, () -> tx2.executeWithoutResult(status ->
                jdbcTemplate.update(
                        "INSERT INTO user_stories (project_id, story_number, title, story_points) VALUES (?, 0, 'Zero Number', 5)",
                        f.project().getId())));
    }
}
