package com.sdlc.platform.requirement.dto;

import com.sdlc.platform.requirement.model.TaskStatus;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.UUID;

public record UpdateTaskRequest(
        @NotBlank(message = "Task title is required")
        @Size(max = 200, message = "Task title cannot exceed 200 characters")
        String title,

        @Size(max = 1000, message = "Task description cannot exceed 1000 characters")
        String description,

        TaskStatus status,

        @DecimalMin(value = "0.0", message = "Estimated hours cannot be negative")
        @DecimalMax(value = "999.99", message = "Estimated hours cannot exceed 999.99")
        BigDecimal estimatedHours,

        @DecimalMin(value = "0.0", message = "Actual hours cannot be negative")
        @DecimalMax(value = "999.99", message = "Actual hours cannot exceed 999.99")
        BigDecimal actualHours,

        UUID assigneeId,

        Long version
) {
    public UpdateTaskRequest(
            String title,
            String description,
            TaskStatus status,
            BigDecimal estimatedHours,
            BigDecimal actualHours,
            UUID assigneeId
    ) {
        this(title, description, status, estimatedHours, actualHours, assigneeId, null);
    }
}
