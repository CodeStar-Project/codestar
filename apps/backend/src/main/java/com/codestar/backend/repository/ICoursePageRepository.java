package com.codestar.backend.repository;

import com.codestar.backend.model.CoursePage;
import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ICoursePageRepository extends JpaRepository<CoursePage, UUID> {

    List<CoursePage> findByCourseIdOrderByOrderIndexAsc(UUID courseId);

    void deleteByCourseId(UUID courseId);
}
