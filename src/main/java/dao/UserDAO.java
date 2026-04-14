package dao;

import model.StaffBean;
import java.sql.*;

/**
 * UserDAO — handles user authentication for PRAS.
 *
 * Queries the 'staff' table joined with 'department' so we get
 * the department name in a single round-trip.
 */
public class UserDAO {

    /**
     * Authenticates a user by email + password.
     *
     * @param email    email from the login form
     * @param password plain-text password from the login form
     * @return populated StaffBean if credentials match; null otherwise
     */
    public StaffBean authenticate(String email, String password) {

        final String sql =
            "SELECT s.staff_id, s.full_name, s.email, s.role, s.staff_role, " +
            "       s.department_id, d.department_name " +
            "FROM   staff s " +
            "LEFT JOIN department d ON s.department_id = d.department_id " +
            "WHERE  s.email = ? " +
            "  AND  s.password = ? " +
            "  AND  s.is_deleted = 0";   // do not allow login for soft-deleted accounts

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, email.trim().toLowerCase());
            ps.setString(2, password);

            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    StaffBean user = new StaffBean();
                    user.setStaffId(rs.getInt("staff_id"));
                    user.setFullName(rs.getString("full_name"));
                    user.setEmail(rs.getString("email"));
                    user.setRole(rs.getString("role"));
                    user.setStaffRole(rs.getString("staff_role"));
                    user.setDepartmentId(rs.getInt("department_id"));
                    // dept name is null for Procurement Officer
                    String deptName = rs.getString("department_name");
                    user.setDepartmentName(deptName != null ? deptName : "All Departments");
                    return user;
                }
            }

        } catch (SQLException e) {
            System.err.println("[UserDAO] authenticate() error: " + e.getMessage());
            e.printStackTrace();
        }
        return null;
    }
}