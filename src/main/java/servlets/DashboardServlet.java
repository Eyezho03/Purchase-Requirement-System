package servlets;

import dao.RequisitionDAO;
import model.StaffBean;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * DashboardServlet — loads role-specific counts and forwards to dashboard.jsp.
 *
 * GET /dashboard
 *
 * Counts loaded depend on the logged-in user's role:
 *   STAFF               → their own total, pending, approved, rejected
 *   HOD                 → department totals
 *   Procurement Officer → system-wide totals
 */
@WebServlet("/dashboard")
public class DashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // ── Access guard ───────────────────────────────────────────────────
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        StaffBean user = (StaffBean) session.getAttribute("user");
        RequisitionDAO dao = new RequisitionDAO();

        // ── Role-specific counts ───────────────────────────────────────────
        if (user.isStaff()) {
            // Staff dashboard: their own numbers
            req.setAttribute("myTotal",    dao.countByStaff(user.getStaffId()));
            req.setAttribute("myPending",  countStaffPending(dao, user.getStaffId()));
            req.setAttribute("myApproved", countStaffApproved(dao, user.getStaffId()));
            req.setAttribute("myRejected", countStaffRejected(dao, user.getStaffId()));

        } else if (user.isHOD()) {
            // HOD dashboard: their department's numbers
            int deptId = user.getDepartmentId();
            req.setAttribute("deptTotal",       dao.countByDept(deptId));
            req.setAttribute("deptPendingHOD",  dao.countPendingHOD(deptId));
            req.setAttribute("deptApproved",    countDeptApproved(dao, deptId));
            req.setAttribute("deptRejected",    countDeptRejected(dao, deptId));

        } else {
            // Procurement Officer dashboard: system-wide
            req.setAttribute("sysTotal",           dao.countAll());
            req.setAttribute("sysPendingProcure",  dao.countPendingProcurement());
            req.setAttribute("sysApproved",        dao.countApproved());
            req.setAttribute("sysRejected",        dao.countRejected());
        }

        req.getRequestDispatcher("/dashboard.jsp").forward(req, resp);
    }

    // ── Helpers for per-staff counts (no dedicated DAO method needed) ──────
    private int countStaffPending(RequisitionDAO dao, int staffId) {
        return (int) dao.getRequisitionsByStaff(staffId).stream()
            .filter(r -> r.getStatus().startsWith("Pending")).count();
    }
    private int countStaffApproved(RequisitionDAO dao, int staffId) {
        return (int) dao.getRequisitionsByStaff(staffId).stream()
            .filter(r -> "Approved".equals(r.getStatus())).count();
    }
    private int countStaffRejected(RequisitionDAO dao, int staffId) {
        return (int) dao.getRequisitionsByStaff(staffId).stream()
            .filter(r -> "Rejected".equals(r.getStatus())).count();
    }

    // ── Helpers for department-level counts ────────────────────────────────
    private int countDeptApproved(RequisitionDAO dao, int deptId) {
        return (int) dao.getRequisitionsByDepartment(deptId).stream()
            .filter(r -> "Approved".equals(r.getStatus())).count();
    }
    private int countDeptRejected(RequisitionDAO dao, int deptId) {
        return (int) dao.getRequisitionsByDepartment(deptId).stream()
            .filter(r -> "Rejected".equals(r.getStatus())).count();
    }
}