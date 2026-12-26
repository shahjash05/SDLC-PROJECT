package com.sdlc.platform.testing;

import com.sdlc.platform.auth.model.Role;
import com.sdlc.platform.auth.model.RoleName;
import com.sdlc.platform.auth.model.User;
import com.sdlc.platform.auth.repository.RoleRepository;
import com.sdlc.platform.auth.repository.UserRepository;
import com.sdlc.platform.organization.model.OrgMemberRole;
import com.sdlc.platform.organization.model.Organization;
import com.sdlc.platform.organization.model.OrganizationMember;
import com.sdlc.platform.organization.repository.OrganizationMemberRepository;
import com.sdlc.platform.organization.repository.OrganizationRepository;
import com.sdlc.platform.project.model.Project;
import com.sdlc.platform.project.repository.ProjectRepository;
import com.sdlc.platform.security.UserPrincipal;
import com.sdlc.platform.testing.dto.DefectSummaryDto;
import com.sdlc.platform.testing.dto.TestCaseSummaryDto;
import com.sdlc.platform.testing.model.Defect;
import com.sdlc.platform.testing.model.DefectSeverity;
import com.sdlc.platform.testing.model.DefectStatus;
import com.sdlc.platform.testing.model.TestCase;
import com.sdlc.platform.testing.model.TestCaseStatus;
import com.sdlc.platform.testing.model.TestPriority;
import com.sdlc.platform.testing.model.TestSuite;
import com.sdlc.platform.testing.repository.DefectRepository;
import com.sdlc.platform.testing.repository.TestCaseRepository;
import com.sdlc.platform.testing.repository.TestSuiteRepository;
import com.sdlc.platform.testing.service.TestingService;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * Verifies that dynamic JPA Specification queries in TestingService execute cleanly
 * against real PostgreSQL 16 (dev profile) for matching, nonmatching, and unfiltered cases.
 */
@SpringBootTest
@ActiveProfiles("dev")
@Transactional
class PostgresSpecificationIntegrationTest {

    @Autowired
    private EntityManager entityManager;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private OrganizationRepository organizationRepository;

    @Autowired
    private OrganizationMemberRepository organizationMemberRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private TestSuiteRepository testSuiteRepository;

    @Autowired
    private TestCaseRepository testCaseRepository;

    @Autowired
    private DefectRepository defectRepository;

    @Autowired
    private TestingService testingService;

    @Test
    void combinedJpaSpecifications_executeAccuratelyAgainstPostgres() {
        String suffix = UUID.randomUUID().toString().substring(0, 8);
        Role devRole = roleRepository.findByName(RoleName.ROLE_DEVELOPER)
                .orElseGet(() -> roleRepository.save(new Role(RoleName.ROLE_DEVELOPER, "Developer")));

        User owner = new User("pg_owner_" + suffix + "@test.com", "pg_owner_" + suffix, "hash", "PG Owner");
        owner.addRole(devRole);
        owner = userRepository.save(owner);

        User member = new User("pg_member_" + suffix + "@test.com", "pg_member_" + suffix, "hash", "PG Member");
        member.addRole(devRole);
        member = userRepository.save(member);

        Organization org = organizationRepository.save(
                new Organization("PG Spec Org " + suffix, "pg-spec-org-" + suffix, "Postgres spec test", owner));
        organizationMemberRepository.save(new OrganizationMember(org, owner, OrgMemberRole.OWNER));
        organizationMemberRepository.save(new OrganizationMember(org, member, OrgMemberRole.MEMBER));

        String projectKey = "P" + suffix.substring(0, 5).toUpperCase();
        Project project = projectRepository.save(
                new Project(org, null, "PG Spec Project " + suffix, projectKey, "Postgres spec project", owner));

        TestSuite smokeSuite = testSuiteRepository.save(new TestSuite(project, "PG Smoke", "Smoke tests", owner));
        TestSuite regSuite = testSuiteRepository.save(new TestSuite(project, "PG Regression", "Regression tests", owner));

        TestCase tcMatch = testCaseRepository.save(new TestCase(
                project, smokeSuite, 1, "PG Match Case", "desc", "pre", "steps", "exp",
                TestPriority.HIGH, TestCaseStatus.ACTIVE, owner));
        testCaseRepository.save(new TestCase(
                project, regSuite, 2, "PG Wrong Suite Case", "desc", "pre", "steps", "exp",
                TestPriority.HIGH, TestCaseStatus.ACTIVE, owner));
        testCaseRepository.save(new TestCase(
                project, smokeSuite, 3, "PG Wrong Status Priority Case", "desc", "pre", "steps", "exp",
                TestPriority.LOW, TestCaseStatus.DRAFT, owner));

        Defect defectMatch = defectRepository.save(new Defect(
                project, 1, "PG Critical Match", "desc", "steps", "exp", "act",
                DefectSeverity.CRITICAL, TestPriority.HIGH, DefectStatus.OPEN,
                tcMatch, null, member, owner));
        defectRepository.save(new Defect(
                project, 2, "PG Different Assignee", "desc", "steps", "exp", "act",
                DefectSeverity.CRITICAL, TestPriority.HIGH, DefectStatus.OPEN,
                tcMatch, null, owner, owner));
        defectRepository.save(new Defect(
                project, 3, "PG Unassigned Low Resolved", "desc", "steps", "exp", "act",
                DefectSeverity.LOW, TestPriority.LOW, DefectStatus.RESOLVED,
                null, null, null, owner));

        entityManager.flush();
        entityManager.clear();

        UserPrincipal principal = UserPrincipal.create(owner);

        // 1. Test Cases: matching combined filter
        List<TestCaseSummaryDto> matchingCases = testingService.getTestCasesForProject(
                project.getId(), smokeSuite.getId(), TestCaseStatus.ACTIVE, TestPriority.HIGH, principal);
        assertEquals(1, matchingCases.size());
        assertEquals(tcMatch.getId(), matchingCases.get(0).id());

        // 2. Test Cases: nonmatching combined filter (valid values, no overlapping row in Postgres)
        List<TestCaseSummaryDto> nonMatchingCases = testingService.getTestCasesForProject(
                project.getId(), smokeSuite.getId(), TestCaseStatus.ACTIVE, TestPriority.LOW, principal);
        assertTrue(nonMatchingCases.isEmpty());

        // 3. Test Cases: unfiltered returns all 3 sorted by caseNumber ascending
        List<TestCaseSummaryDto> allCases = testingService.getTestCasesForProject(
                project.getId(), null, null, null, principal);
        assertEquals(3, allCases.size());
        assertEquals(1, allCases.get(0).caseNumber());
        assertEquals(3, allCases.get(2).caseNumber());

        // 4. Defects: matching 4-way combined filter
        List<DefectSummaryDto> matchingDefects = testingService.getDefectsForProject(
                project.getId(), DefectStatus.OPEN, DefectSeverity.CRITICAL, TestPriority.HIGH, member.getId(), principal);
        assertEquals(1, matchingDefects.size());
        assertEquals(defectMatch.getId(), matchingDefects.get(0).id());

        // 5. Defects: nonmatching combined filter (valid combination, empty result set)
        List<DefectSummaryDto> nonMatchingDefects = testingService.getDefectsForProject(
                project.getId(), DefectStatus.IN_PROGRESS, DefectSeverity.CRITICAL, TestPriority.HIGH, member.getId(), principal);
        assertTrue(nonMatchingDefects.isEmpty());

        // 6. Defects: unfiltered returns all 3 sorted by defectNumber descending
        List<DefectSummaryDto> allDefects = testingService.getDefectsForProject(
                project.getId(), null, null, null, null, principal);
        assertEquals(3, allDefects.size());
        assertEquals(3, allDefects.get(0).defectNumber());
        assertEquals(1, allDefects.get(2).defectNumber());
    }
}
