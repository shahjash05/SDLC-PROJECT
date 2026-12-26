package com.sdlc.platform.requirement;

import com.fasterxml.jackson.databind.ObjectMapper;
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
import com.sdlc.platform.requirement.dto.CreateStoryRequest;
import com.sdlc.platform.requirement.dto.CreateTaskRequest;
import com.sdlc.platform.requirement.dto.UpdateStoryRequest;
import com.sdlc.platform.requirement.dto.UpdateStoryStatusRequest;
import com.sdlc.platform.requirement.dto.UpdateTaskRequest;
import com.sdlc.platform.requirement.model.StoryPriority;
import com.sdlc.platform.requirement.model.StoryStatus;
import com.sdlc.platform.requirement.model.TaskItem;
import com.sdlc.platform.requirement.model.TaskStatus;
import com.sdlc.platform.requirement.model.UserStory;
import com.sdlc.platform.requirement.repository.TaskItemRepository;
import com.sdlc.platform.requirement.repository.UserStoryRepository;
import com.sdlc.platform.security.JwtTokenProvider;
import com.sdlc.platform.sprint.model.Sprint;
import com.sdlc.platform.sprint.repository.SprintRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;

import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class RequirementControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private OrganizationRepository organizationRepository;

    @Autowired
    private OrganizationMemberRepository organizationMemberRepository;

    @Autowired
    private ProjectRepository projectRepository;

    @Autowired
    private SprintRepository sprintRepository;

    @Autowired
    private UserStoryRepository userStoryRepository;

    @Autowired
    private TaskItemRepository taskItemRepository;

    @Autowired
    private JwtTokenProvider jwtTokenProvider;

    private User orgOwner;
    private User orgDev;
    private User outsider;
    private Organization organization;
    private Project project;
    private Sprint sprint;
    private String ownerToken;
    private String devToken;
    private String outsiderToken;

    @BeforeEach
    void setUp() {
        Role devRole = roleRepository.findByName(RoleName.ROLE_DEVELOPER)
                .orElseGet(() -> roleRepository.save(new Role(RoleName.ROLE_DEVELOPER, "Dev")));

        orgOwner = userRepository.save(new User("owner@reqtest.com", "reqowner", "hash", "Req Owner"));
        orgOwner.addRole(devRole);
        ownerToken = "Bearer " + jwtTokenProvider.generateToken(orgOwner);

        orgDev = userRepository.save(new User("dev@reqtest.com", "reqdev", "hash", "Req Dev"));
        orgDev.addRole(devRole);
        devToken = "Bearer " + jwtTokenProvider.generateToken(orgDev);

        outsider = userRepository.save(new User("outsider@reqtest.com", "reqoutsider", "hash", "Req Outsider"));
        outsider.addRole(devRole);
        outsiderToken = "Bearer " + jwtTokenProvider.generateToken(outsider);

        organization = organizationRepository.save(new Organization("Fintech Lab", "fintech-lab", "Fintech Lab", orgOwner));
        organizationMemberRepository.save(new OrganizationMember(organization, orgOwner, OrgMemberRole.OWNER));
        organizationMemberRepository.save(new OrganizationMember(organization, orgDev, OrgMemberRole.MEMBER));

        project = projectRepository.save(new Project(organization, null, "Crypto Wallet", "WALLET", "Decentralized wallet", orgOwner));
        sprint = sprintRepository.save(new Sprint(project, "Sprint 1", "Core keys", LocalDate.now(), LocalDate.now().plusDays(14), orgOwner));
    }

    @Test
    void createStory_withAcceptanceCriteriaAndPoints_success() throws Exception {
        CreateStoryRequest request = new CreateStoryRequest(
                "As a user I want to generate a new seed phrase so that my keys are safe",
                "User should be guided through 12-word seed phrase backup",
                "Given I click generate, when words display, then I must confirm word #3 and #7",
                StoryPriority.HIGH,
                5,
                sprint.getId(),
                orgDev.getId()
        );

        mockMvc.perform(post("/api/v1/projects/" + project.getId() + "/stories")
                        .header("Authorization", devToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.storyNumber").value(1))
                .andExpect(jsonPath("$.data.storyKey").value("WALLET-1"))
                .andExpect(jsonPath("$.data.priority").value("HIGH"))
                .andExpect(jsonPath("$.data.storyPoints").value(5))
                .andExpect(jsonPath("$.data.assigneeUsername").value("reqdev"))
                .andExpect(jsonPath("$.data.sprintName").value("Sprint 1"))
                .andExpect(jsonPath("$.data.status").value("TODO"));
    }

    @Test
    void createStory_withAssigneeOutsideOrg_rejected() throws Exception {
        CreateStoryRequest request = new CreateStoryRequest(
                "Story with outside assignee",
                "Desc",
                "AC",
                StoryPriority.LOW,
                1,
                null,
                outsider.getId() // not in organization
        );

        mockMvc.perform(post("/api/v1/projects/" + project.getId() + "/stories")
                        .header("Authorization", ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message", containsString("Assignee must be a member of the project's organization")));
    }

    @Test
    void createStory_outsiderForbidden() throws Exception {
        CreateStoryRequest request = new CreateStoryRequest("Outsider story", "Desc", "AC", StoryPriority.LOW, 1, null, null);

        mockMvc.perform(post("/api/v1/projects/" + project.getId() + "/stories")
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(request)))
                .andExpect(status().isForbidden());
    }

    @Test
    void listStories_backlogAndSprintFilters() throws Exception {
        // Story 1 in backlog
        UserStory s1 = new UserStory(project, 1, "Backlog Story", "Desc", "AC", StoryPriority.MEDIUM, 3, null, orgOwner);
        userStoryRepository.save(s1);

        // Story 2 in sprint
        UserStory s2 = new UserStory(project, 2, "Sprint Story", "Desc", "AC", StoryPriority.HIGH, 8, orgDev, orgOwner);
        s2.setSprint(sprint);
        s2.setStatus(StoryStatus.TODO);
        userStoryRepository.save(s2);

        // Query backlog only
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories?backlogOnly=true")
                        .header("Authorization", devToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].storyKey").value("WALLET-1"));

        // Query sprint only
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories?sprintId=" + sprint.getId())
                        .header("Authorization", devToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].storyKey").value("WALLET-2"));
    }

    @Test
    void updateStoryStatus_quickTransition_success() throws Exception {
        UserStory story = new UserStory(project, 1, "Story To Move", "Desc", "AC", StoryPriority.MEDIUM, 2, orgDev, orgOwner);
        story.setSprint(sprint);
        story.setStatus(StoryStatus.TODO);
        story = userStoryRepository.save(story);

        UpdateStoryStatusRequest statusReq = new UpdateStoryStatusRequest(StoryStatus.IN_PROGRESS);

        mockMvc.perform(patch("/api/v1/stories/" + story.getId() + "/status")
                        .header("Authorization", devToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(statusReq)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("IN_PROGRESS"));
    }

    @Test
    void taskItemCrud_underStory_success() throws Exception {
        UserStory story = new UserStory(project, 1, "Parent Story", "Desc", "AC", StoryPriority.MEDIUM, 3, orgDev, orgOwner);
        story = userStoryRepository.save(story);

        // Create Task
        CreateTaskRequest createTask = new CreateTaskRequest(
                "Write BIP-39 mnemonic generator",
                "Use secure PRNG",
                new BigDecimal("4.5"),
                orgDev.getId()
        );

        mockMvc.perform(post("/api/v1/stories/" + story.getId() + "/tasks")
                        .header("Authorization", devToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(createTask)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.title").value("Write BIP-39 mnemonic generator"))
                .andExpect(jsonPath("$.data.status").value("TODO"))
                .andExpect(jsonPath("$.data.estimatedHours").value(4.5));

        // Get tasks
        mockMvc.perform(get("/api/v1/stories/" + story.getId() + "/tasks")
                        .header("Authorization", devToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)));

        UUID taskId = taskItemRepository.findByStoryIdOrderByCreatedAtAsc(story.getId()).get(0).getId();

        // Update task status
        UpdateTaskRequest updateTask = new UpdateTaskRequest(
                "Write BIP-39 mnemonic generator",
                "Done and unit tested",
                TaskStatus.DONE,
                new BigDecimal("4.5"),
                new BigDecimal("3.5"),
                orgDev.getId()
        );

        mockMvc.perform(put("/api/v1/tasks/" + taskId)
                        .header("Authorization", devToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(updateTask)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("DONE"))
                .andExpect(jsonPath("$.data.actualHours").value(3.5));

        // Delete task
        mockMvc.perform(delete("/api/v1/tasks/" + taskId)
                        .header("Authorization", devToken))
                .andExpect(status().isOk());

        // Now empty
        mockMvc.perform(get("/api/v1/stories/" + story.getId() + "/tasks")
                        .header("Authorization", devToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(0)));
    }

    @Test
    void crossOrganizationIsolation_sprintAndStoryEndpointsRejected() throws Exception {
        // Organization A (existing project & sprint) with one story
        UserStory orgAStory = new UserStory(project, 1, "Org A Secret Story", "Desc", "AC", StoryPriority.HIGH, 5, orgDev, orgOwner);
        orgAStory.setSprint(sprint);
        orgAStory.setStatus(StoryStatus.TODO);
        orgAStory = userStoryRepository.save(orgAStory);
        TaskItem orgATask = taskItemRepository.save(new TaskItem(orgAStory, "Org A Task", "Task desc", new BigDecimal("2.0"), orgDev));

        // Second project & sprint inside Organization A (same org, different project)
        Project orgASecondProject = projectRepository.save(new Project(organization, null, "Org A Second", "ORGA2", "Second", orgOwner));
        Sprint orgASecondSprint = sprintRepository.save(new Sprint(orgASecondProject, "Org A2 Sprint", "Goal", LocalDate.now(), LocalDate.now().plusDays(7), orgOwner));

        // Organization B with its own user, project, sprint, and story
        Organization orgB = organizationRepository.save(new Organization("Org B Corp", "org-b-corp", "Org B", outsider));
        organizationMemberRepository.save(new OrganizationMember(orgB, outsider, OrgMemberRole.OWNER));
        Project orgBProject = projectRepository.save(new Project(orgB, null, "Org B Project", "ORGB", "Org B Proj", outsider));
        Sprint orgBSprint = sprintRepository.save(new Sprint(orgBProject, "Org B Sprint", "Goal", LocalDate.now(), LocalDate.now().plusDays(7), outsider));
        UserStory orgBStory = new UserStory(orgBProject, 1, "Org B Story", "Desc", "AC", StoryPriority.MEDIUM, 3, outsider, outsider);
        orgBStory.setSprint(orgBSprint);
        orgBStory = userStoryRepository.save(orgBStory);

        // Authorized Org A user can read Org A records
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories?sprintId=" + sprint.getId())
                        .header("Authorization", devToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].title").value("Org A Secret Story"));

        // Org B user cannot read Org A stories via Org A project or direct story/task endpoints
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories")
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/v1/stories/" + orgAStory.getId())
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());
        mockMvc.perform(get("/api/v1/stories/" + orgAStory.getId() + "/tasks")
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());

        // CRITICAL REGRESSION: Org B user passing Org A's sprintId on Org B's own project must be rejected (403)
        mockMvc.perform(get("/api/v1/projects/" + orgBProject.getId() + "/stories?sprintId=" + sprint.getId())
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());

        // Same-org user passing a sprintId from a different project must be rejected (404)
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories?sprintId=" + orgASecondSprint.getId())
                        .header("Authorization", devToken))
                .andExpect(status().isNotFound());

        // Cross-org sprintId rejected during story create & update (403)
        CreateStoryRequest crossOrgCreate = new CreateStoryRequest("Cross org story", "Desc", "AC", StoryPriority.LOW, 1, sprint.getId(), outsider.getId());
        mockMvc.perform(post("/api/v1/projects/" + orgBProject.getId() + "/stories")
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(crossOrgCreate)))
                .andExpect(status().isForbidden());

        UpdateStoryRequest crossOrgUpdateSprint = new UpdateStoryRequest("Org B Story", "Desc", "AC", StoryStatus.TODO, StoryPriority.MEDIUM, 3, sprint.getId(), outsider.getId());
        mockMvc.perform(put("/api/v1/stories/" + orgBStory.getId())
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(crossOrgUpdateSprint)))
                .andExpect(status().isForbidden());

        // Cross-org assignee rejected on update (409)
        UpdateStoryRequest crossOrgAssignee = new UpdateStoryRequest("Org B Story", "Desc", "AC", StoryStatus.TODO, StoryPriority.MEDIUM, 3, orgBSprint.getId(), orgDev.getId());
        mockMvc.perform(put("/api/v1/stories/" + orgBStory.getId())
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(crossOrgAssignee)))
                .andExpect(status().isConflict());

        // Cross-org mutations on stories and nested tasks rejected (403)
        UpdateStoryRequest mutateOrgA = new UpdateStoryRequest("Tampered", "Desc", "AC", StoryStatus.DONE, StoryPriority.LOW, 1, null, null);
        mockMvc.perform(put("/api/v1/stories/" + orgAStory.getId())
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(mutateOrgA)))
                .andExpect(status().isForbidden());

        mockMvc.perform(patch("/api/v1/stories/" + orgAStory.getId() + "/status")
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new UpdateStoryStatusRequest(StoryStatus.DONE))))
                .andExpect(status().isForbidden());

        mockMvc.perform(delete("/api/v1/stories/" + orgAStory.getId())
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());

        mockMvc.perform(post("/api/v1/stories/" + orgAStory.getId() + "/tasks")
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new CreateTaskRequest("Evil task", "Desc", BigDecimal.ONE, null))))
                .andExpect(status().isForbidden());

        mockMvc.perform(put("/api/v1/tasks/" + orgATask.getId())
                        .header("Authorization", outsiderToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(new UpdateTaskRequest("Evil", "Desc", TaskStatus.DONE, BigDecimal.ONE, BigDecimal.ONE, null))))
                .andExpect(status().isForbidden());

        mockMvc.perform(delete("/api/v1/tasks/" + orgATask.getId())
                        .header("Authorization", outsiderToken))
                .andExpect(status().isForbidden());
    }

    @Test
    void removedOrgMemberCannotDeleteStoryTheyPreviouslyCreated() throws Exception {
        UserStory devStory = userStoryRepository.save(
                new UserStory(project, 10, "Dev Story", "Desc", "AC", StoryPriority.LOW, 1, orgDev, orgDev)
        );

        // Remove orgDev from organization
        OrganizationMember membership = organizationMemberRepository
                .findByOrganizationIdAndUserId(organization.getId(), orgDev.getId())
                .orElseThrow();
        organizationMemberRepository.delete(membership);

        mockMvc.perform(delete("/api/v1/stories/" + devStory.getId())
                        .header("Authorization", devToken))
                .andExpect(status().isForbidden());
    }

    @Test
    void storyAndTaskFilteringAndValidation_invalidParamsAndRanges_return400() throws Exception {
        // 1. Unsupported query param on /stories -> 400
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories")
                        .param("sort", "nonexistent")
                        .header("Authorization", ownerToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message", org.hamcrest.Matchers.containsString("Unsupported query parameter")));

        // 2. Invalid StoryStatus enum query param -> 400
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories")
                        .param("status", "NOT_A_STORY_STATUS")
                        .header("Authorization", ownerToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message", org.hamcrest.Matchers.containsString("Invalid value for parameter 'status'")));

        // 3. Conflicting backlogOnly=true with sprintId -> 400
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories")
                        .param("backlogOnly", "true")
                        .param("sprintId", sprint.getId().toString())
                        .header("Authorization", ownerToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));

        // 4. Malformed sprintId UUID -> 400
        mockMvc.perform(get("/api/v1/projects/" + project.getId() + "/stories")
                        .param("sprintId", "bad-uuid")
                        .header("Authorization", ownerToken))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false))
                .andExpect(jsonPath("$.message", org.hamcrest.Matchers.containsString("Invalid UUID")));

        // 5. Task estimatedHours exceeding NUMERIC(5,2) max (999.99) -> 400
        String storyRes = mockMvc.perform(post("/api/v1/projects/" + project.getId() + "/stories")
                        .header("Authorization", ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                { "title": "Task Range Story", "storyPoints": 3 }
                                """))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString();
        String storyId = objectMapper.readTree(storyRes).get("data").get("id").asText();

        mockMvc.perform(post("/api/v1/stories/" + storyId + "/tasks")
                        .header("Authorization", ownerToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("""
                                {
                                  "title": "Overestimated Task",
                                  "estimatedHours": 1000.00
                                }
                                """))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }
}
