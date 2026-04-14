package model;

import java.io.Serializable;

/**
 * StaffBean — represents one authenticated user.
 *
 * Stored in the HTTP session after login:
 *   session.setAttribute("user", staffBean);
 *
 * Accessed in JSP / Servlets via:
 *   StaffBean user = (StaffBean) session.getAttribute("user");
 */
public class StaffBean implements Serializable {

    private static final long serialVersionUID = 2001L;

    // ── Fields (map to staff table columns) ──────────────────────────────────
    private int    staffId;
    private String fullName;
    private String email;
    private String role;           // "STAFF" | "HOD" | "Procurement Officer"
    private String staffRole;      // "Lecturer" | "Technician" | "Administrator" | ...
    private int    departmentId;
    private String departmentName;

    // ── No-arg constructor (required by JavaBean spec) ────────────────────────
    public StaffBean() {}

    // ── Getters ───────────────────────────────────────────────────────────────
    public int    getStaffId()        { return staffId; }
    public String getFullName()       { return fullName; }
    public String getEmail()          { return email; }
    public String getRole()           { return role; }
    public String getStaffRole()      { return staffRole; }
    public int    getDepartmentId()   { return departmentId; }
    public String getDepartmentName() { return departmentName; }

    // ── Setters ───────────────────────────────────────────────────────────────
    public void setStaffId(int staffId)              { this.staffId = staffId; }
    public void setFullName(String fullName)          { this.fullName = fullName; }
    public void setEmail(String email)                { this.email = email; }
    public void setRole(String role)                  { this.role = role; }
    public void setStaffRole(String staffRole)        { this.staffRole = staffRole; }
    public void setDepartmentId(int departmentId)     { this.departmentId = departmentId; }
    public void setDepartmentName(String deptName)    { this.departmentName = deptName; }

    // ── Convenience role-check helpers ───────────────────────────────────────
    public boolean isStaff()              { return "STAFF".equals(role); }
    public boolean isHOD()                { return "HOD".equals(role); }
    public boolean isProcurementOfficer() { return "Procurement Officer".equals(role); }
}