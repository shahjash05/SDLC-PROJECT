package com.sdlc.platform.common;

import com.sdlc.platform.auth.model.Role;
import com.sdlc.platform.auth.model.RoleName;
import com.sdlc.platform.auth.model.User;
import com.sdlc.platform.auth.repository.RoleRepository;
import com.sdlc.platform.auth.repository.UserRepository;
import com.sdlc.platform.security.JwtTokenProvider;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/**
 * Integration tests for the health-check and restricted Actuator endpoints.
 * Runs with the test profile (H2 in-memory — no live DB needed).
 */
@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class HealthControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private RoleRepository roleRepository;

    @Autowired
    private JwtTokenProvider jwtTokenProvider;

    private String devToken;
    private String adminToken;

    @BeforeEach
    void setUp() {
        Role devRole = roleRepository.findByName(RoleName.ROLE_DEVELOPER)
                .orElseGet(() -> roleRepository.save(new Role(RoleName.ROLE_DEVELOPER, "Developer")));
        Role adminRole = roleRepository.findByName(RoleName.ROLE_ADMIN)
                .orElseGet(() -> roleRepository.save(new Role(RoleName.ROLE_ADMIN, "Admin")));

        User devUser = userRepository.save(new User("healthdev@example.com", "healthdev", "hash", "Health Dev"));
        devUser.addRole(devRole);
        devToken = "Bearer " + jwtTokenProvider.generateToken(devUser);

        User adminUser = userRepository.save(new User("healthadmin@example.com", "healthadmin", "hash", "Health Admin"));
        adminUser.addRole(adminRole);
        adminToken = "Bearer " + jwtTokenProvider.generateToken(adminUser);
    }

    @Test
    void pingEndpoint_returns200AndPong() throws Exception {
        mockMvc.perform(get("/api/v1/ping"))
               .andExpect(status().isOk())
               .andExpect(content().string("pong"));
    }

    @Test
    void healthEndpoint_returns200WithStatusUp() throws Exception {
        mockMvc.perform(get("/api/v1/health")
                   .accept(MediaType.APPLICATION_JSON))
               .andExpect(status().isOk())
               .andExpect(jsonPath("$.success").value(true))
               .andExpect(jsonPath("$.data.status").value("UP"))
               .andExpect(jsonPath("$.data.service").value("sdlc-platform"));
    }

    @Test
    void actuatorHealth_anonymousAndNonAdminDoNotReceiveSensitiveDetails_adminReceivesDetails() throws Exception {
        // Anonymous: 200 UP without components/details
        mockMvc.perform(get("/actuator/health")
                   .accept(MediaType.APPLICATION_JSON))
               .andExpect(status().isOk())
               .andExpect(jsonPath("$.status").value("UP"))
               .andExpect(jsonPath("$.components").doesNotExist());

        // Authenticated non-admin: 200 UP without components/details
        mockMvc.perform(get("/actuator/health")
                   .header("Authorization", devToken)
                   .accept(MediaType.APPLICATION_JSON))
               .andExpect(status().isOk())
               .andExpect(jsonPath("$.status").value("UP"))
               .andExpect(jsonPath("$.components").doesNotExist());

        // Authenticated admin: 200 UP with components and db details
        mockMvc.perform(get("/actuator/health")
                   .header("Authorization", adminToken)
                   .accept(MediaType.APPLICATION_JSON))
               .andExpect(status().isOk())
               .andExpect(jsonPath("$.status").value("UP"))
               .andExpect(jsonPath("$.components.db.status").value("UP"));
    }

    @Test
    void actuatorSensitiveEndpoints_restrictedByRole() throws Exception {
        // Anonymous requests to non-health actuator endpoints are rejected (401)
        for (String path : new String[]{
                "/actuator/info",
                "/actuator/metrics",
                "/actuator/env",
                "/actuator/configprops",
                "/actuator/mappings",
                "/actuator/threaddump",
                "/actuator/heapdump",
                "/actuator/loggers"
        }) {
            mockMvc.perform(get(path))
                   .andExpect(status().isUnauthorized());
        }

        // Non-admin authenticated user receives 403 Forbidden
        mockMvc.perform(get("/actuator/info").header("Authorization", devToken))
               .andExpect(status().isForbidden());
        mockMvc.perform(get("/actuator/metrics").header("Authorization", devToken))
               .andExpect(status().isForbidden());
        mockMvc.perform(get("/actuator/env").header("Authorization", devToken))
               .andExpect(status().isForbidden());

        // Admin user can access exposed info/metrics, while sensitive env/dumps are not exposed (404)
        mockMvc.perform(get("/actuator/info").header("Authorization", adminToken))
               .andExpect(status().isOk());
        mockMvc.perform(get("/actuator/metrics").header("Authorization", adminToken))
               .andExpect(status().isOk());
        mockMvc.perform(get("/actuator/env").header("Authorization", adminToken))
               .andExpect(status().isNotFound());
        mockMvc.perform(get("/actuator/heapdump").header("Authorization", adminToken))
               .andExpect(status().isNotFound());
    }
}
