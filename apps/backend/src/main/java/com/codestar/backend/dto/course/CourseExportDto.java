package com.codestar.backend.dto.course;

import java.util.List;
import java.util.Map;

public record CourseExportDto(int version, CourseMeta course, List<PageExport> pages) {

    public static final int CURRENT_VERSION = 1;

    public record CourseMeta(String title, String slug, String description, String category, String level) {}

    public record PageExport(String title, List<BlockExport> blocks) {}

    public record BlockExport(String kind, Map<String, Object> payload) {}
}
