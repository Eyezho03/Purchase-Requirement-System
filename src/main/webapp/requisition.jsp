<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.StaffBean, model.RequisitionBean, java.util.List" %>
<%
    StaffBean user = (StaffBean) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }

    List<RequisitionBean> reqs = (List<RequisitionBean>) request.getAttribute("requisitions");
    String successMsg = (String) request.getAttribute("successMsg");
    String errorMsg   = (String) request.getAttribute("errorMsg");
    String role       = user.getRole();
    int    count      = (reqs != null) ? reqs.size() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Requisitions — PRAS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body { background:#f1f5f9; font-family:'Segoe UI',sans-serif; }
        .pras-wrap { display:flex; min-height:100vh; }
        .sidebar { width:230px; min-width:230px; background:linear-gradient(180deg,#0f172a,#1e3a5f);
            display:flex; flex-direction:column; padding:1.5rem 1rem; }
        .sb-brand { text-align:center; color:#fff; padding-bottom:1.2rem;
            border-bottom:1px solid rgba(255,255,255,.08); margin-bottom:1.2rem; }
        .sb-brand .logo { font-size:1.8rem; }
        .sb-brand .abbr { font-size:1rem; font-weight:800; color:#60a5fa; }
        .sb-brand .name { font-size:.72rem; color:#94a3b8; line-height:1.3; }
        .sb-link { display:flex; align-items:center; gap:.6rem; color:#94a3b8;
            text-decoration:none; padding:.6rem .9rem; border-radius:8px; font-size:.85rem;
            margin-bottom:.15rem; transition:all .15s; }
        .sb-link:hover, .sb-link.active { background:rgba(255,255,255,.1); color:#fff; }
        .sb-link .ico { width:20px; text-align:center; }
        .sb-spacer { flex:1; }
        .sb-user { padding:.7rem .9rem; border-top:1px solid rgba(255,255,255,.07); margin-top:.5rem; }
        .sb-user .nm { color:#cbd5e1; font-size:.8rem; font-weight:600; }
        .sb-user .sb { color:#64748b; font-size:.72rem; }
        .sb-logout { color:#f87171 !important; margin-top:.3rem; }
        .sb-logout:hover { background:rgba(248,113,113,.12) !important; }
        .pras-main { flex:1; padding:2rem 2.5rem; overflow-y:auto; min-width:0; }

        /* Alerts */
        .a-success { background:#f0fdf4; border:1.5px solid #86efac; color:#166534;
            border-radius:9px; padding:.8rem 1.1rem; margin-bottom:1rem; font-size:.87rem; }
        .a-error   { background:#fef2f2; border:1.5px solid #fca5a5; color:#991b1b;
            border-radius:9px; padding:.8rem 1.1rem; margin-bottom:1rem; font-size:.87rem; }

        /* Role info bar */
        .role-bar { background:#fff; border-radius:10px; padding:1rem 1.4rem;
            box-shadow:0 1px 3px rgba(0,0,0,.07); margin-bottom:1.5rem;
            display:flex; align-items:center; justify-content:space-between; flex-wrap:wrap; gap:.5rem; }
        .role-bar h5 { margin:0; font-weight:700; color:#0f172a; font-size:1rem; }
        .role-bar .sub { font-size:.78rem; color:#64748b; margin-top:.2rem; }
        .role-pill { padding:.25rem .85rem; border-radius:20px; font-size:.72rem; font-weight:700; }
        .rp-STAFF { background:#dbeafe; color:#1e40af; }
        .rp-HOD   { background:#fef3c7; color:#92400e; }
        .rp-PO    { background:#d1fae5; color:#065f46; }

        /* Form card */
        .form-card { background:#fff; border-radius:12px; padding:1.4rem 1.6rem;
            box-shadow:0 1px 3px rgba(0,0,0,.07); border-top:4px solid #2563eb; margin-bottom:1.5rem; }
        .form-card h6 { font-weight:700; color:#0f172a; margin-bottom:1rem; }
        .form-label  { font-size:.8rem; font-weight:600; color:#374151; }
        .form-control { border:1.5px solid #e2e8f0; border-radius:8px; font-size:.88rem; }
        .form-control:focus { border-color:#2563eb; box-shadow:0 0 0 3px rgba(37,99,235,.12); }

        /* Table */
        .tbl-card { background:#fff; border-radius:12px;
            box-shadow:0 1px 3px rgba(0,0,0,.07); overflow:hidden; }
        .tbl-head { padding:.9rem 1.3rem; display:flex; justify-content:space-between;
            align-items:center; border-bottom:1px solid #f1f5f9; }
        .tbl-head h6 { margin:0; font-weight:700; color:#0f172a; font-size:.9rem; }
        table thead th { background:#0f172a; color:#fff; font-size:.73rem;
            font-weight:600; text-transform:uppercase; letter-spacing:.4px;
            padding:.7rem .9rem; border:none; white-space:nowrap; }
        table tbody td { padding:.7rem .9rem; border-color:#f1f5f9;
            font-size:.85rem; vertical-align:middle; }
        table tbody tr:hover { background:#f8fafc; }

        /* Status badges */
        .sb { padding:.28rem .75rem; border-radius:20px; font-size:.7rem; font-weight:700;
              display:inline-block; white-space:nowrap; }
        .sb-ph  { background:#fef3c7; color:#92400e; }   /* Pending_HOD */
        .sb-ha  { background:#dbeafe; color:#1e40af; }   /* HOD_Approved */
        .sb-pp  { background:#fde8d8; color:#9a3412; }   /* Pending_Procurement */
        .sb-app { background:#d1fae5; color:#065f46; }   /* Approved */
        .sb-rej { background:#fee2e2; color:#991b1b; }   /* Rejected */

        /* Buttons */
        .btn-view { background:linear-gradient(135deg,#1e3a5f,#2563eb); color:#fff;
            border:none; border-radius:6px; padding:.28rem .75rem; font-size:.75rem;
            font-weight:600; text-decoration:none; transition:opacity .2s; }
        .btn-view:hover { opacity:.85; color:#fff; }
        .btn-approve { background:#059669; color:#fff; border:none; border-radius:6px;
            padding:.28rem .75rem; font-size:.75rem; font-weight:600; text-decoration:none; }
        .btn-approve:hover { background:#047857; color:#fff; }
        .btn-submit { background:linear-gradient(135deg,#1e3a5f,#2563eb); color:#fff;
            border:none; border-radius:8px; padding:.55rem 1.4rem; font-size:.88rem;
            font-weight:600; cursor:pointer; transition:opacity .2s; }
        .btn-submit:hover { opacity:.9; }

        /* Empty state */
        .empty { padding:3rem; text-align:center; color:#94a3b8; }
        .empty .ei { font-size:2.4rem; margin-bottom:.7rem; }
        .empty .et { font-weight:600; color:#475569; margin-bottom:.3rem; font-size:.9rem; }
        .empty .es { font-size:.8rem; }

        /* Status helper function */
    </style>
</head>
<body>
<div class="pras-wrap">

<!-- SIDEBAR -->
<aside class="sidebar">
    <div class="sb-brand">
        <div class="logo">📋</div>
        <div class="abbr">PRAS</div>
        <div class="name">Purchase Requisition<br>Approval System</div>
    </div>
    <a class="sb-link" href="<%= request.getContextPath() %>/dashboard"><span class="ico">🏠</span> Dashboard</a>
    <a class="sb-link active" href="<%= request.getContextPath() %>/requisition"><span class="ico">📄</span> Requisitions</a>
    <% if (!"STAFF".equals(role)) { %>
    <a class="sb-link" href="<%= request.getContextPath() %>/approval"><span class="ico">✅</span> Approvals</a>
    <% } %>
    <a class="sb-link" href="<%= request.getContextPath() %>/history"><span class="ico">📜</span> History</a>
    <div class="sb-spacer"></div>
    <div class="sb-user">
        <div class="nm"><%= user.getFullName() %></div>
        <div class="sb"><%= role %></div>
    </div>
    <a class="sb-link sb-logout" href="<%= request.getContextPath() %>/logout"><span class="ico">🚪</span> Logout</a>
</aside>

<!-- MAIN -->
<main class="pras-main">

    <!-- Alerts -->
    <% if (successMsg != null) { %><div class="a-success">✅ <%= successMsg %></div><% } %>
    <% if (errorMsg   != null) { %><div class="a-error">❌ <%= errorMsg %></div><% } %>

    <!-- Role bar -->
    <div class="role-bar">
        <div>
            <h5>📄 Requisitions</h5>
            <div class="sub">
                <%
                    if ("STAFF".equals(role))
                        out.print("Showing your submissions — " + user.getDepartmentName());
                    else if ("HOD".equals(role))
                        out.print("Showing Pending_HOD requisitions — " + user.getDepartmentName());
                    else
                        out.print("Showing Pending_Procurement requisitions — All Departments");
                %>
            </div>
        </div>
        <span class="role-pill <%= "Procurement Officer".equals(role) ? "rp-PO" : "rp-" + role %>">
            <%= role %>
        </span>
    </div>

    <!-- SUBMIT FORM (STAFF only) -->
    <% if ("STAFF".equals(role)) { %>
    <div class="form-card">
        <h6>➕ Submit New Requisition</h6>
        <form id="reqForm"
              action="<%= request.getContextPath() %>/requisition"
              method="post"
              onsubmit="return validateReq()">

            <div class="row g-3">
                <div class="col-md-6">
                    <label class="form-label">Item / Service Name <span class="text-danger">*</span></label>
                    <input type="text" class="form-control" id="iName" name="itemName"
                           maxlength="200" placeholder="e.g. Dell Laptops, Lab Chemicals" required>
                    <div class="text-danger" style="font-size:.75rem; margin-top:.2rem"
                         id="iNameErr"></div>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Qty <span class="text-danger">*</span></label>
                    <input type="number" class="form-control" id="qty" name="quantity"
                           min="1" max="10000" placeholder="1" required oninput="calcTotal()">
                    <div class="text-danger" style="font-size:.75rem; margin-top:.2rem"
                         id="qtyErr"></div>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Unit Cost (KES) <span class="text-danger">*</span></label>
                    <input type="number" class="form-control" id="cost" name="unitCost"
                           min="0.01" step="0.01" placeholder="0.00" required oninput="calcTotal()">
                    <div class="text-danger" style="font-size:.75rem; margin-top:.2rem"
                         id="costErr"></div>
                </div>
                <div class="col-md-2">
                    <label class="form-label">Total (KES)</label>
                    <input type="text" class="form-control" id="total" readonly
                           style="background:#f8fafc; font-weight:700;" placeholder="Auto-calculated">
                </div>
                <div class="col-12">
                    <label class="form-label">Purpose / Justification</label>
                    <textarea class="form-control" name="purpose" rows="2" maxlength="500"
                              placeholder="Briefly explain why this is needed..."></textarea>
                </div>
            </div>
            <div class="mt-3 d-flex gap-2 align-items-center">
                <button type="submit" class="btn-submit">📤 Submit Requisition</button>
                <button type="button" class="btn btn-sm btn-outline-secondary"
                        onclick="clearForm()">Clear</button>
                <span style="font-size:.78rem; color:#64748b; margin-left:.5rem;">
                    Department: <strong><%= user.getDepartmentName() %></strong>
                </span>
            </div>
        </form>
    </div>
    <% } %>

    <!-- REQUISITIONS TABLE -->
    <div class="tbl-card">
        <div class="tbl-head">
            <h6>📋
                <% if ("STAFF".equals(role))                  out.print("My Requisitions");
                   else if ("HOD".equals(role))               out.print("Pending HOD Approval — " + user.getDepartmentName());
                   else                                        out.print("Pending Procurement Officer Review"); %>
            </h6>
            <span style="font-size:.78rem; color:#64748b;"><%= count %> record(s)</span>
        </div>
        <div class="table-responsive">
            <table class="table mb-0">
                <thead>
                    <tr>
                        <th>#</th>
                        <th>Submitted By</th>
                        <th>Department</th>
                        <th>Item Name</th>
                        <th>Qty</th>
                        <th>Unit Cost</th>
                        <th>Total Cost</th>
                        <th>Status</th>
                        <th>Date</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (reqs != null && !reqs.isEmpty()) {
                        for (RequisitionBean r : reqs) {
                            // Pick status badge CSS class
                            String sc = "sb ";
                            switch (r.getStatus()) {
                                case "Pending_HOD":         sc += "sb-ph";  break;
                                case "HOD_Approved":        sc += "sb-ha";  break;
                                case "Pending_Procurement": sc += "sb-pp";  break;
                                case "Approved":            sc += "sb-app"; break;
                                case "Rejected":            sc += "sb-rej"; break;
                                default:                    sc += "sb-ph";
                            }
                            // Display label (replace underscore)
                            String statusLabel = r.getStatus().replace("_", " ");
                %>
                <tr>
                    <td style="color:#94a3b8; font-size:.78rem"><%= r.getRequisitionId() %></td>
                    <td><strong><%= r.getStaffName() %></strong></td>
                    <td style="font-size:.82rem; color:#64748b"><%= r.getDepartmentName() %></td>
                    <td><%= r.getItemName() %></td>
                    <td><%= r.getQuantity() %></td>
                    <td style="font-size:.83rem"><%= String.format("%,.2f", r.getUnitCost()) %></td>
                    <td><strong><%= String.format("%,.2f", r.getTotalCost()) %></strong></td>
                    <td><span class="<%= sc %>"><%= statusLabel %></span></td>
                    <td style="font-size:.75rem; color:#94a3b8; white-space:nowrap">
                        <%= r.getCreatedDate() %>
                    </td>
                    <td style="white-space:nowrap">
                        <a href="<%= request.getContextPath() %>/approval?id=<%= r.getRequisitionId() %>"
                           class="btn-view">View</a>
                        <%
                            boolean showApprove =
                                ("HOD".equals(role) && "Pending_HOD".equals(r.getStatus())
                                    && r.getDepartmentId() == user.getDepartmentId())
                             || ("Procurement Officer".equals(role) && "Pending_Procurement".equals(r.getStatus()));
                        %>
                        <% if (showApprove) { %>
                        <a href="<%= request.getContextPath() %>/approval?id=<%= r.getRequisitionId() %>"
                           class="btn-approve ms-1">Review</a>
                        <% } %>
                    </td>
                </tr>
                <%      }
                    } else { %>
                <tr><td colspan="10">
                    <div class="empty">
                        <div class="ei">📭</div>
                        <div class="et">No requisitions found</div>
                        <div class="es">
                            <%
                                if ("STAFF".equals(role))
                                    out.print("Use the form above to submit your first requisition.");
                                else if ("HOD".equals(role))
                                    out.print("No Pending_HOD requisitions in " + user.getDepartmentName() + ".");
                                else
                                    out.print("No Pending_Procurement requisitions. Check back after HOD approvals.");
                            %>
                        </div>
                    </div>
                </td></tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>

</main>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
    function validateReq() {
        let ok = true;
        document.getElementById('iNameErr').textContent = '';
        document.getElementById('qtyErr').textContent   = '';
        document.getElementById('costErr').textContent  = '';

        const name = document.getElementById('iName').value.trim();
        const qty  = parseFloat(document.getElementById('qty').value);
        const cost = parseFloat(document.getElementById('cost').value);

        if (!name) { document.getElementById('iNameErr').textContent = 'Item name is required.'; ok=false; }
        if (!qty  || qty  <= 0) { document.getElementById('qtyErr').textContent  = 'Quantity must be > 0.'; ok=false; }
        if (!cost || cost <= 0) { document.getElementById('costErr').textContent = 'Unit cost must be > 0.'; ok=false; }
        return ok;
    }

    function calcTotal() {
        const q = parseFloat(document.getElementById('qty').value)  || 0;
        const c = parseFloat(document.getElementById('cost').value) || 0;
        document.getElementById('total').value = (q > 0 && c > 0)
            ? (q * c).toLocaleString('en-KE', {minimumFractionDigits:2}) : '';
    }

    function clearForm() {
        document.getElementById('reqForm').reset();
        document.getElementById('total').value = '';
    }
</script>
</body>
</html>