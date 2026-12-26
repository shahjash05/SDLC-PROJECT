package com.sdlc.platform.organization.repository;

import com.sdlc.platform.organization.model.Organization;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface OrganizationRepository extends JpaRepository<Organization, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM Organization o WHERE o.id = :id")
    Optional<Organization> findByIdForUpdate(@Param("id") UUID id);

    boolean existsBySlug(String slug);

    Optional<Organization> findBySlug(String slug);

    @Query("SELECT om.organization FROM OrganizationMember om WHERE om.user.id = :userId ORDER BY om.organization.createdAt DESC")
    List<Organization> findAllByUserId(@Param("userId") UUID userId);

    List<Organization> findAllByOrderByCreatedAtDesc();
}
