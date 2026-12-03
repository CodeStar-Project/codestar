package com.codestar.backend.model;

import java.util.Objects;

public enum Role {
    STUDENT(10),
    TEACHER(20),
    ADMIN(30),
    SUPER_ADMIN(40);

    private final int privilegeLevel;

    Role(int privilegeLevel) {
        this.privilegeLevel = privilegeLevel;
    }

    public boolean isAtLeast(Role other) {
        Objects.requireNonNull(other, "other role must not be null");
        return this.privilegeLevel >= other.privilegeLevel;
    }
}
