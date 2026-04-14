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

/**
 * RequisitionServlet — lists and submits requisitions.
 *
 * GET  /requisition → load role-filtered list → forward to requisition.jsp
 * POST /requisition → validate + submit new requisition → PRG redirect
 *
 * ════════════════════════════════════════════════════════════════════
 *  ROLE → DATA MAPPING (the main fix):
 *
 *  STAFF               → getRequisitionsByStaff(staffId)
 *                        Staff see ONLY their own submissions.
 *
 *  HOD                 → getRequisitionsForHOD(departmentId)
 *                        HOD sees ONLY Pending_HOD from their department.
 *
 *  Procurement Officer → getRequisitionsForProcurement()
 *                        Sees all Pending_Procurement from all departments.
 * ════════════════════════════════════════════════════════════════════
 */
@WebServlet("/requisition")
public class RequisitionServlet extends HttpServlet {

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

        // ── THE FIX: role-specific DAO call ───────────────────────────────
        List<RequisitionBean> list;

        if (user.isStaff()) {
            // Staff: own submissions only (all statuses, own rows only)
            list = dao.getRequisitionsByStaff(user.getStaffId());

        } else if (user.isHOD()) {
            // HOD: Pending_HOD from their department ONLY
            list = dao.getRequisitionsForHOD(user.getDepartmentId());

        } else {
            // Procurement Officer: Pending_Procurement from all departments
            list = dao.getRequisitionsForProcurement();
        }

        req.setAttribute("requisitions", list);

        // Transfer flash messages (set by POST and survive the redirect)
        flashToRequest(req);

        req.getRequestDispatcher("/requisition.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // ── Access guard ───────────────────────────────────────────────────
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        StaffBean user = (StaffBean) session.getAttribute("user");

        // Only STAFF may submit requisitions
        if (!user.isStaff()) {
            flash(session, "errorMsg", "Only Staff members can submit requisitions.");
            resp.sendRedirect(req.getContextPath() + "/requisition");
            return;
        }

        // ── Read form parameters ───────────────────────────────────────────
        String itemName = param(req, "itemName");
        String qtyStr   = param(req, "quantity");
        String costStr  = param(req, "unitCost");
        String purpose  = param(req, "purpose");

        // ── Server-side validation ─────────────────────────────────────────
        if (itemName.isEmpty()) {
            flash(session, "errorMsg", "Item/service name is required.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }
        if (itemName.length() > 200) {
            flash(session, "errorMsg", "Item name is too long (max 200 characters).");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }
        if (qtyStr.isEmpty()) {
            flash(session, "errorMsg", "Quantity is required.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }
        if (costStr.isEmpty()) {
            flash(session, "errorMsg", "Unit cost is required.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }

        int    qty;
        double cost;
        try {
            qty  = Integer.parseInt(qtyStr);
            cost = Double.parseDouble(costStr);
        } catch (NumberFormatException e) {
            flash(session, "errorMsg", "Quantity must be a whole number and cost must be a decimal number.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }

        if (qty <= 0) {
            flash(session, "errorMsg", "Quantity must be greater than zero.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }
        if (cost <= 0) {
            flash(session, "errorMsg", "Unit cost must be greater than zero.");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }
        if (qty > 10000) {
            flash(session, "errorMsg", "Quantity seems too high. Please verify (max 10,000 per request).");
            resp.sendRedirect(req.getContextPath() + "/requisition"); return;
        }

        // ── Build bean using staff's department ────────────────────────────
        RequisitionBean r = new RequisitionBean();
        r.setStaffId(user.getStaffId());
        r.setDepartmentId(user.getDepartmentId()); // always from session (tamper-proof)
        r.setItemName(itemName);
        r.setQuantity(qty);
        r.setUnitCost(cost);
        r.setTotalCost(qty * cost);
        r.setPurpose(purpose.isEmpty() ? "Not specified" : purpose);

        // ── Persist and redirect (PRG pattern) ────────────────────────────
        boolean saved = new RequisitionDAO().submitRequisition(r);
        if (saved) {
            flash(session, "successMsg",
                "Requisition submitted successfully and is now awaiting HOD approval.");
        } else {
            flash(session, "errorMsg",
                "A database error occurred. Requisition was not saved. Please try again.");
        }
        resp.sendRedirect(req.getContextPath() + "/requisition");
    }

    // ── Helpers ────────────────────────────────────────────────────────────
    private String param(HttpServletRequest req, String name) {
        String v = req.getParameter(name);
        return v != null ? v.trim() : "";
    }

    private void flash(HttpSession session, String key, String value) {
        session.setAttribute(key, value);
    }

    /** Moves flash messages from session to request scope (read-once). */
    private void flashToRequest(HttpServletRequest req) {
        HttpSession s = req.getSession(false);
        if (s == null) return;
        String ok  = (String) s.getAttribute("successMsg");
        String err = (String) s.getAttribute("errorMsg");
        if (ok  != null) { req.setAttribute("successMsg", ok);  s.removeAttribute("successMsg"); }
        if (err != null) { req.setAttribute("errorMsg",  err);  s.removeAttribute("errorMsg");   }
    }
}