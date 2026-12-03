package com.codestar.backend.repository;

import com.codestar.backend.model.CourseBlock;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ICourseBlockRepository extends JpaRepository<CourseBlock, UUID> {}
