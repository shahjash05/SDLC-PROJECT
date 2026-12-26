package com.sdlc.platform.common;

import jakarta.servlet.http.HttpServletRequest;

import java.util.Enumeration;
import java.util.Set;

/**
 * Shared validation helpers for query parameters and request inputs.
 */
public final class RequestValidationUtils {

    private RequestValidationUtils() {
    }

    /**
     * Ensures that all query parameters supplied on a request belong to the supported set.
     */
    public static void validateAllowedQueryParams(HttpServletRequest request, Set<String> allowedParams) {
        if (request == null) {
            return;
        }
        Enumeration<String> paramNames = request.getParameterNames();
        while (paramNames.hasMoreElements()) {
            String paramName = paramNames.nextElement();
            if (!allowedParams.contains(paramName)) {
                throw new IllegalArgumentException("Unsupported query parameter: '" + paramName + "'.");
            }
        }
    }
}
