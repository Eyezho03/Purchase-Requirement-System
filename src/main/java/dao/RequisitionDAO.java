package dao;

import model.ApprovalBean;
import model.RequisitionBean;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

/**
 * RequisitionDAO — all DB operations for requisitions and approvals.
 *
 * ════════════════════════════════════════════════════════════════════
 *  STATUS FLOW (fixed in this version):
 *
 *  1. Staff submits → status = 'Pending_HOD'
 *  2. HOD approves  → status = 'Pending_Procurement'  (was wrong before)
 *     HOD rejects   → status = 'Rejected'
 *  3. Procurement Officer approves → status = 'Approved'
 *     Procurement Officer rejects  → status = 'Rejected'
 *
 *  ROLE → DAO METHOD MAPPING (the core fix):
 *    STAFF               → getRequisitionsByStaff(staffId)
 *    HOD                 → getRequisitionsForHOD(departmentId)  ← dept filtered!
 *    Procurement Officer → getRequisitionsForProcurement()
 * ════════════════════════════════════════════════════════════════════
 */
public class RequisitionDAO {

    // ── Shared base SELECT ────────────────────────────────────────────────────
    // Joins staff and department so JSP can display names without extra queries.
    private static final String BASE_SELECT =
        "SELECT r.requisition_id, r.staff_id, r.department_id, " +
        "       r.item_name, r.quantity, r.unit_cost, r.total_cost, " +
        "       r.purpose, r.status, r.is_deleted, r.created_date, r.updated_date, " +
        "       s.full_name   AS staff_name, " +
        "       d.department_name " +
        "FROM   requisition r " +
        "JOIN   staff      s ON r.staff_id      = s.staff_id " +
        "JOIN   department d ON r.department_id = d.department_id ";

    // ════════════════════════════════════════════════════════════════════════
    //  STAFF QUERIES
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Returns all non-deleted requisitions submitted by one staff member.
     * Staff can only see their own requests.
     *
     * @param staffId PK of the logged-in staff member
     */
    public List<RequisitionBean> getRequisitionsByStaff(int staffId) {
        return runQuery(
            BASE_SELECT +
            "WHERE r.staff_id = ? AND r.is_deleted = 0 " +
            "ORDER BY r.created_date DESC",
            ps -> ps.setInt(1, staffId)
        );
    }

    // ════════════════════════════════════════════════════════════════════════
    //  HOD QUERIES — DEPARTMENT FILTERED
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Returns requisitions from a specific department that are waiting
     * for HOD approval (status = 'Pending_HOD').
     *
     * HOD MUST NOT see other departments — that is enforced here by
     * the department_id filter.
     *
     * @param departmentId the HOD's own department PK
     */
    public List<RequisitionBean> getRequisitionsForHOD(int departmentId) {
        return runQuery(
            BASE_SELECT +
            "WHERE r.department_id = ? " +
            "  AND r.status = 'Pending_HOD' " +
            "  AND r.is_deleted = 0 " +
            "ORDER BY r.created_date DESC",
            ps -> ps.setInt(1, departmentId)
        );
    }

    /**
     * Returns ALL non-deleted requisitions from the HOD's department
     * (used for the HOD's full history view).
     *
     * @param departmentId the HOD's own department PK
     */
    public List<RequisitionBean> getRequisitionsByDepartment(int departmentId) {
        return runQuery(
            BASE_SELECT +
            "WHERE r.department_id = ? AND r.is_deleted = 0 " +
            "ORDER BY r.created_date DESC",
            ps -> ps.setInt(1, departmentId)
        );
    }

    // ════════════════════════════════════════════════════════════════════════
    //  PROCUREMENT OFFICER QUERIES — ALL DEPARTMENTS
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Returns requisitions waiting for Procurement Officer final approval.
     * Status = 'Pending_Procurement' — these are HOD-approved requisitions.
     *
     * Procurement Officer sees ALL departments (no dept filter).
     */
    public List<RequisitionBean> getRequisitionsForProcurement() {
        return runQuery(
            BASE_SELECT +
            "WHERE r.status = 'Pending_Procurement' AND r.is_deleted = 0 " +
            "ORDER BY r.created_date DESC",
            ps -> {}   // no parameters needed
        );
    }

    /**
     * Returns ALL non-deleted requisitions across all departments.
     * Used for the Procurement Officer's full history view.
     */
    public List<RequisitionBean> getAllRequisitionsHistory() {
        return runQuery(
            BASE_SELECT +
            "WHERE r.is_deleted = 0 " +
            "ORDER BY r.created_date DESC",
            ps -> {}
        );
    }

    // ════════════════════════════════════════════════════════════════════════
    //  SINGLE ROW LOOKUP
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Retrieves one requisition by its primary key.
     * Returns null if not found.
     */
    public RequisitionBean getById(int requisitionId) {
        List<RequisitionBean> list = runQuery(
            BASE_SELECT + "WHERE r.requisition_id = ?",
            ps -> ps.setInt(1, requisitionId)
        );
        return list.isEmpty() ? null : list.get(0);
    }

    // ════════════════════════════════════════════════════════════════════════
    //  SUBMIT NEW REQUISITION
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Inserts a new requisition row.
     * Sets status = 'Pending_HOD' automatically.
     * department_id is copied from the submitting staff member's dept.
     */
    public boolean submitRequisition(RequisitionBean req) {
        final String sql =
            "INSERT INTO requisition " +
            "(staff_id, department_id, item_name, quantity, unit_cost, total_cost, purpose, status) " +
            "VALUES (?, ?, ?, ?, ?, ?, ?, 'Pending_HOD')";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1,    req.getStaffId());
            ps.setInt(2,    req.getDepartmentId());
            ps.setString(3, req.getItemName());
            ps.setInt(4,    req.getQuantity());
            ps.setDouble(5, req.getUnitCost());
            ps.setDouble(6, req.getTotalCost());
            ps.setString(7, req.getPurpose() != null ? req.getPurpose().trim() : "");

            return ps.executeUpdate() > 0;

        } catch (SQLException e) {
            System.err.println("[RequisitionDAO] submitRequisition() error: " + e.getMessage());
            e.printStackTrace();
            return false;
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    //  PROCESS APPROVAL — transactional INSERT + UPDATE
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Records an approval/rejection decision and updates the requisition status.
     *
     * Decision matrix:
     * ┌───────────────────┬───────────┬──────────────────────┐
     * │ Stage             │ Decision  │ New Status           │
     * ├───────────────────┼───────────┼──────────────────────┤
     * │ HOD               │ Approved  │ Pending_Procurement  │
     * │ HOD               │ Rejected  │ Rejected             │
     * │ Procurement Officer│ Approved │ Approved             │
     * │ Procurement Officer│ Rejected │ Rejected             │
     * └───────────────────┴───────────┴──────────────────────┘
     *
     * Uses a DB transaction so both the INSERT and UPDATE are atomic.
     *
     * @param requisitionId  PK of the requisition being decided
     * @param approverId     PK of the staff member making the decision
     * @param decision       "Approved" or "Rejected"
     * @param comment        optional remark
     * @param stage          "HOD" or "Procurement Officer"
     */
    public boolean processApproval(int requisitionId, int approverId,
                                   String decision, String comment, String stage) {

        // Determine the new status based on stage + decision
        String newStatus;
        if ("HOD".equals(stage)) {
            newStatus = "Approved".equals(decision) ? "Pending_Procurement" : "Rejected";
        } else {
            // Procurement Officer stage
            newStatus = "Approved".equals(decision) ? "Approved" : "Rejected";
        }

        final String insertApproval =
            "INSERT INTO approval (requisition_id, approver_id, decision, comment, approval_stage) " +
            "VALUES (?, ?, ?, ?, ?)";

        final String updateRequisition =
            "UPDATE requisition SET status = ? WHERE requisition_id = ?";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);  // BEGIN TRANSACTION

            // Step 1: record the approval decision
            try (PreparedStatement ps1 = conn.prepareStatement(insertApproval)) {
                ps1.setInt(1,    requisitionId);
                ps1.setInt(2,    approverId);
                ps1.setString(3, decision);
                ps1.setString(4, comment != null ? comment.trim() : "");
                ps1.setString(5, stage);
                ps1.executeUpdate();
            }

            // Step 2: update the requisition status
            try (PreparedStatement ps2 = conn.prepareStatement(updateRequisition)) {
                ps2.setString(1, newStatus);
                ps2.setInt(2,    requisitionId);
                ps2.executeUpdate();
            }

            conn.commit();  // COMMIT both changes
            return true;

        } catch (SQLException e) {
            System.err.println("[RequisitionDAO] processApproval() error: " + e.getMessage());
            e.printStackTrace();
            try { if (conn != null) conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
            return false;
        } finally {
            if (conn != null) {
                try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
            }
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    //  APPROVAL HISTORY for one requisition
    // ════════════════════════════════════════════════════════════════════════

    /**
     * Returns the full decision history for one requisition, oldest first.
     */
    public List<ApprovalBean> getApprovalHistory(int requisitionId) {
        List<ApprovalBean> list = new ArrayList<>();
        final String sql =
            "SELECT a.approval_id, a.requisition_id, a.approver_id, " +
            "       a.decision, a.comment, a.approval_stage, a.approval_date, " +
            "       s.full_name AS approver_name " +
            "FROM   approval a " +
            "JOIN   staff s ON a.approver_id = s.staff_id " +
            "WHERE  a.requisition_id = ? " +
            "ORDER BY a.approval_date ASC";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, requisitionId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ApprovalBean ab = new ApprovalBean();
                    ab.setApprovalId(rs.getInt("approval_id"));
                    ab.setRequisitionId(rs.getInt("requisition_id"));
                    ab.setApproverId(rs.getInt("approver_id"));
                    ab.setApproverName(rs.getString("approver_name"));
                    ab.setDecision(rs.getString("decision"));
                    ab.setComment(rs.getString("comment"));
                    ab.setApprovalStage(rs.getString("approval_stage"));
                    ab.setApprovalDate(rs.getTimestamp("approval_date"));
                    list.add(ab);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RequisitionDAO] getApprovalHistory() error: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    // ════════════════════════════════════════════════════════════════════════
    //  DASHBOARD COUNT HELPERS
    // ════════════════════════════════════════════════════════════════════════

    /** Total non-deleted requisitions in the whole system. */
    public int countAll() {
        return count("SELECT COUNT(*) FROM requisition WHERE is_deleted = 0");
    }

    /** Requisitions with status = 'Pending_HOD' for a specific department. */
    public int countPendingHOD(int departmentId) {
        return count(
            "SELECT COUNT(*) FROM requisition " +
            "WHERE status='Pending_HOD' AND department_id=" + departmentId +
            " AND is_deleted=0");
    }

    /** Requisitions with status = 'Pending_Procurement' (all departments). */
    public int countPendingProcurement() {
        return count(
            "SELECT COUNT(*) FROM requisition " +
            "WHERE status='Pending_Procurement' AND is_deleted=0");
    }

    /** Requisitions with status = 'Approved' (all departments). */
    public int countApproved() {
        return count(
            "SELECT COUNT(*) FROM requisition WHERE status='Approved' AND is_deleted=0");
    }

    /** Requisitions with status = 'Rejected' (all departments). */
    public int countRejected() {
        return count(
            "SELECT COUNT(*) FROM requisition WHERE status='Rejected' AND is_deleted=0");
    }

    /** Count for staff: their own total requisitions. */
    public int countByStaff(int staffId) {
        return count(
            "SELECT COUNT(*) FROM requisition " +
            "WHERE staff_id=" + staffId + " AND is_deleted=0");
    }

    /** Count all non-deleted requisitions in a department. */
    public int countByDept(int departmentId) {
        return count(
            "SELECT COUNT(*) FROM requisition " +
            "WHERE department_id=" + departmentId + " AND is_deleted=0");
    }

    // ════════════════════════════════════════════════════════════════════════
    //  PRIVATE HELPERS
    // ════════════════════════════════════════════════════════════════════════

    @FunctionalInterface
    private interface PSetter {
        void set(PreparedStatement ps) throws SQLException;
    }

    /**
     * Generic SELECT helper — executes the query, maps each row to a
     * RequisitionBean, and returns the list.
     */
    private List<RequisitionBean> runQuery(String sql, PSetter setter) {
        List<RequisitionBean> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            setter.set(ps);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    RequisitionBean r = new RequisitionBean();
                    r.setRequisitionId(rs.getInt("requisition_id"));
                    r.setStaffId(rs.getInt("staff_id"));
                    r.setStaffName(rs.getString("staff_name"));
                    r.setDepartmentId(rs.getInt("department_id"));
                    r.setDepartmentName(rs.getString("department_name"));
                    r.setItemName(rs.getString("item_name"));
                    r.setQuantity(rs.getInt("quantity"));
                    r.setUnitCost(rs.getDouble("unit_cost"));
                    r.setTotalCost(rs.getDouble("total_cost"));
                    r.setPurpose(rs.getString("purpose"));
                    r.setStatus(rs.getString("status"));
                    r.setIsDeleted(rs.getInt("is_deleted"));
                    r.setCreatedDate(rs.getTimestamp("created_date"));
                    r.setUpdatedDate(rs.getTimestamp("updated_date"));
                    list.add(r);
                }
            }
        } catch (SQLException e) {
            System.err.println("[RequisitionDAO] runQuery() error: " + e.getMessage());
            e.printStackTrace();
        }
        return list;
    }

    /** Executes SELECT COUNT(*) and returns the integer. */
    private int count(String sql) {
        try (Connection conn = DBConnection.getConnection();
             Statement st   = conn.createStatement();
             ResultSet rs   = st.executeQuery(sql)) {
            return rs.next() ? rs.getInt(1) : 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }
}