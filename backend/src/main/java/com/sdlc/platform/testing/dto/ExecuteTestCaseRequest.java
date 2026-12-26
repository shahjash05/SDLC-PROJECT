package com.sdlc.platform.testing.dto;

import com.sdlc.platform.testing.model.TestExecutionStatus;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record ExecuteTestCaseRequest(
        @NotNull(message = "Execution status is required (PASSED, FAILED, BLOCKED, SKIPPED)")
        TestExecutionStatus status,

        @NotBlank(message = "Actual result is required")
        String actualResult,

        String notes,

        @Min(value = 0, message = "Execution duration must be non-negative")
        @Max(value = 86_400_000, message = "Execution duration cannot exceed 86400000 ms (24 hours)")
        Integer durationMs
) {
}
