package servlets;

import dao.RequisitionDAO;
import model.ApprovalBean;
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

/**
 * ApprovalServlet — manages the approval workflow.
 *
 * GET  /approval       → list pending items for this approver
 * GET  /approval?id=X  → detail view + decision form
 * POST /approval       → process APPROVED or REJECTED decision
 *
 * Access rules enforced here (second line of defence after JSP hides buttons):
 *   STAFF               → can only view detail of their own requisitions
 *   HOD                 → can only approve/reject from their own department
 *   Procurement Officer → can approve/reject any Pending_Procurement item
 */
@WebServlet("/approval")
public class ApprovalServlet extends HttpServlet {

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
        String idParam = req.getParameter("id");

        if (idParam != null && !idParam.trim().isEmpty()) {
            // ── DETAIL VIEW ─────────────────────────────────────────────────
            int reqId;
            try {
                reqId = Integer.parseInt(idParam.trim());
            } catch (NumberFormatException e) {
                req.setAttribute("errorMsg", "Invalid requisition ID in URL.");
                req.getRequestDispatcher("/approval.jsp").forward(req, resp);
                return;
            }

            RequisitionBean r = dao.getById(reqId);
            if (r == null) {
                req.setAttribute("errorMsg", "Requisition #" + reqId + " was not found.");
                req.getRequestDispatcher("/approval.jsp").forward(req, resp);
                return;
            }

            // STAFF can only see their own requisitions
            if (user.isStaff() && r.getStaffId() != user.getStaffId()) {
                req.setAttribute("errorMsg", "You do not have permission to view this requisition.");
                req.getRequestDispatcher("/approval.jsp").forward(req, resp);
                return;
            }

            // HOD can only see requisitions from their own department
            if (user.isHOD() && r.getDepartmentId() != user.getDepartmentId()) {
                req.setAttribute("errorMsg", "This requisition belongs to a different department.");
                req.getRequestDispatcher("/approval.jsp").forward(req, resp);
                return;
            }

            List<ApprovalBean> history = dao.getApprovalHistory(reqId);
            req.setAttribute("requisition",     r);
            req.setAttribute("approvalHistory", history);
            req.getRequestDispatcher("/approval.jsp").forward(req, resp);

        } else {
            // ── LIST VIEW ────────────────────────────────────────────────────
            List<RequisitionBean> list;
            if (user.isHOD()) {
                list = dao.getRequisitionsForHOD(user.getDepartmentId());
            } else if (user.isProcurementOfficer()) {
                list = dao.getRequisitionsForProcurement();
            } else {
                // STAFF on the approval page: show their own submissions read-only
                list = dao.getRequisitionsByStaff(user.getStaffId());
            }
            req.setAttribute("pendingList", list);
            flashToRequest(req);
            req.getRequestDispatcher("/approval.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        StaffBean user = (StaffBean) session.getAttribute("user");

        // STAFF cannot submit approval decisions
        if (user.isStaff()) {
            flash(session, "errorMsg", "Staff members are not authorised to approve requisitions.");
            resp.sendRedirect(req.getContextPath() + "/approval");
            return;
        }

        // ── Read POST parameters ───────────────────────────────────────────
        String reqIdStr = param(req, "requisitionId");
        String decision = param(req, "decision");
        String comment  = param(req, "comment");

        // Validate decision value
        if (!decision.equals("Approved") && !decision.equals("Rejected")) {
            flash(session, "errorMsg", "Invalid decision value submitted.");
            resp.sendRedirect(req.getContextPath() + "/approval");
            return;
        }

        // Validate requisitionId is a valid integer
        int reqId;
        try {
            reqId = Integer.parseInt(reqIdStr);
        } catch (NumberFormatException e) {
            flash(session, "errorMsg", "Invalid requisition ID.");
            resp.sendRedirect(req.getContextPath() + "/approval");
            return;
        }

        // Load the requisition and verify stage authority
        RequisitionDAO dao = new RequisitionDAO();
        RequisitionBean r  = dao.getById(reqId);

        if (r == null) {
            flash(session, "errorMsg", "Requisition #" + reqId + " not found.");
            resp.sendRedirect(req.getContextPath() + "/approval");
            return;
        }

        // ── HOD: verify this requisition belongs to their department ───────
        if (user.isHOD()) {
            if (r.getDepartmentId() != user.getDepartmentId()) {
                flash(session, "errorMsg",
                    "You are not authorised to approve requisitions from other departments.");
                resp.sendRedirect(req.getContextPath() + "/approval");
                return;
            }
            if (!"Pending_HOD".equals(r.getStatus())) {
                flash(session, "errorMsg",
                    "This requisition is not at the HOD stage (current status: " + r.getStatus() + ").");
                resp.sendRedirect(req.getContextPath() + "/approval");
                return;
            }
        }

        // ── Procurement Officer: verify requisition is at Procurement stage ─
        if (user.isProcurementOfficer()) {
            if (!"Pending_Procurement".equals(r.getStatus())) {
                flash(session, "errorMsg",
                    "This requisition is not at the Procurement Officer stage " +
                    "(current status: " + r.getStatus() + ").");
                resp.sendRedirect(req.getContextPath() + "/approval");
                return;
            }
        }

        // ── Determine approval stage string ───────────────────────────────
        String stage = user.isHOD() ? "HOD" : "Procurement Officer";

        // ── Process the decision ───────────────────────────────────────────
        boolean ok = dao.processApproval(reqId, user.getStaffId(), decision, comment, stage);

        if (ok) {
            flash(session, "successMsg",
                "Requisition #" + reqId + " has been " + decision.toLowerCase() + " successfully.");
        } else {
            flash(session, "errorMsg",
                "A database error occurred while processing your decision. Please try again.");
        }
        resp.sendRedirect(req.getContextPath() + "/approval");
    }

    // ── Helpers ────────────────────────────────────────────────────────────
    private String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }

    private void flash(HttpSession session, String key, String value) {
        session.setAttribute(key, value);
    }

    private void flashToRequest(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return;
        String ok  = (String) s.getAttribute("successMsg");
        String err = (String) s.getAttribute("errorMsg");
        if (ok  != null) { req.setAttribute("successMsg", ok);  s.removeAttribute("successMsg"); }
        if (err != null) { req.setAttribute("errorMsg",  err);  s.removeAttribute("errorMsg");   }
    }
}