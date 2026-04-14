package servlets;

import dao.RequisitionDAO;
import model.RequisitionBean;
import model.StaffBean;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;
import java.util.stream.Collectors;

/**
 * HistoryServlet — displays the full requisition history (non-deleted).
 *
 * GET /history
 *
 * Access per role:
 *   STAFF               → their own history (all statuses)
 *   HOD                 → their department's full history
 *   Procurement Officer → ALL departments, all statuses (full system history)
 *
 * Optional URL filter: /history?status=Approved  (filters by status)
 */
@WebServlet("/history")
public class HistoryServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        StaffBean user = (StaffBean) session.getAttribute("user");
        RequisitionDAO dao = new RequisitionDAO();

        // ── Load full history based on role ────────────────────────────────
        List<RequisitionBean> history;

        if (user.isStaff()) {
            history = dao.getRequisitionsByStaff(user.getStaffId());

        } else if (user.isHOD()) {
            history = dao.getRequisitionsByDepartment(user.getDepartmentId());

        } else {
            // Procurement Officer: complete system history
            history = dao.getAllRequisitionsHistory();
        }

        // ── Optional status filter (from dropdown/link) ────────────────────
        String statusFilter = req.getParameter("status");
        if (statusFilter != null && !statusFilter.isEmpty() && !statusFilter.equals("ALL")) {
            final String filter = statusFilter;
            history = history.stream()
                .filter(r -> filter.equals(r.getStatus()))
                .collect(Collectors.toList());
            req.setAttribute("statusFilter", statusFilter);
        }

        req.setAttribute("historyList", history);
        req.getRequestDispatcher("/history.jsp").forward(req, resp);
    }
}