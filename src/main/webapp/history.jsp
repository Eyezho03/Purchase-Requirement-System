<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.StaffBean, model.RequisitionBean, java.util.List" %>
<%
    StaffBean user = (StaffBean) session.getAttribute("user");
    if (user == null) { response.sendRedirect(request.getContextPath() + "/login"); return; }

    List<RequisitionBean> history = (List<RequisitionBean>) request.getAttribute("historyList");
    String statusFilter = (String) request.getAttribute("statusFilter");
    String role         = user.getRole();
    int count           = (history != null) ? history.size() : 0;
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Requisition History — PRAS</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body{background:#f1f5f9;font-family:'Segoe UI',sans-serif;}
        .pras-wrap{display:flex;min-height:100vh;}
        .sidebar{width:230px;min-width:230px;background:linear-gradient(180deg,#0f172a,#1e3a5f);
            display:flex;flex-direction:column;padding:1.5rem 1rem;}
        .sb-brand{text-align:center;color:#fff;padding-bottom:1.2rem;
            border-bottom:1px solid rgba(255,255,255,.08);margin-bottom:1.2rem;}
        .sb-brand .logo{font-size:1.8rem;} .sb-brand .abbr{font-size:1rem;font-weight:800;color:#60a5fa;}
        .sb-brand .name{font-size:.72rem;color:#94a3b8;line-height:1.3;}
        .sb-link{display:flex;align-items:center;gap:.6rem;color:#94a3b8;text-decoration:none;
            padding:.6rem .9rem;border-radius:8px;font-size:.85rem;margin-bottom:.15rem;transition:all .15s;}
        .sb-link:hover,.sb-link.active{background:rgba(255,255,255,.1);color:#fff;}
        .sb-link .ico{width:20px;text-align:center;}
        .sb-spacer{flex:1;}
        .sb-user{padding:.7rem .9rem;border-top:1px solid rgba(255,255,255,.07);margin-top:.5rem;}
        .sb-user .nm{color:#cbd5e1;font-size:.8rem;font-weight:600;}
        .sb-user .sb{color:#64748b;font-size:.72rem;}
        .sb-logout{color:#f87171 !important;}
        .sb-logout:hover{background:rgba(248,113,113,.12) !important;}
        .pras-main{flex:1;padding:2rem 2.5rem;overflow-y:auto;min-width:0;}

        /* Filter bar */
        .filter-bar{background:#fff;border-radius:10px;padding:1rem 1.4rem;
            box-shadow:0 1px 3px rgba(0,0,0,.07);margin-bottom:1.4rem;
            display:flex;align-items:center;gap:1rem;flex-wrap:wrap;}
        .filter-bar label{font-size:.8rem;font-weight:600;color:#374151;margin-bottom:0;}
        .filter-bar select{border:1.5px solid #e2e8f0;border-radius:8px;padding:.4rem .8rem;
            font-size:.85rem;color:#374151;cursor:pointer;}
        .filter-bar select:focus{border-color:#2563eb;outline:none;}
        .filter-count{margin-left:auto;font-size:.78rem;color:#64748b;}

        /* Table */
        .tbl-card{background:#fff;border-radius:12px;box-shadow:0 1px 3px rgba(0,0,0,.07);overflow:hidden;}
        .tbl-head{padding:.9rem 1.3rem;display:flex;justify-content:space-between;
            align-items:center;border-bottom:1px solid #f1f5f9;}
        .tbl-head h6{margin:0;font-weight:700;color:#0f172a;font-size:.9rem;}
        table thead th{background:#0f172a;color:#fff;font-size:.73rem;font-weight:600;
            text-transform:uppercase;letter-spacing:.4px;padding:.7rem .9rem;border:none;white-space:nowrap;}
        table tbody td{padding:.7rem .9rem;border-color:#f1f5f9;font-size:.85rem;vertical-align:middle;}
        table tbody tr:hover{background:#f8fafc;}

        /* Status badges */
        .sb{padding:.28rem .75rem;border-radius:20px;font-size:.7rem;font-weight:700;display:inline-block;white-space:nowrap;}
        .sb-ph{background:#fef3c7;color:#92400e;} .sb-ha{background:#dbeafe;color:#1e40af;}
        .sb-pp{background:#fde8d8;color:#9a3412;} .sb-app{background:#d1fae5;color:#065f46;}
        .sb-rej{background:#fee2e2;color:#991b1b;}

        .btn-view{background:linear-gradient(135deg,#1e3a5f,#2563eb);color:#fff;border:none;
            border-radius:6px;padding:.28rem .75rem;font-size:.75rem;font-weight:600;text-decoration:none;}
        .btn-view:hover{opacity:.85;color:#fff;}
        .empty{padding:3rem;text-align:center;color:#94a3b8;}
        .empty .ei{font-size:2.4rem;margin-bottom:.7rem;}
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
    <a class="sb-link" href="<%= request.getContextPath() %>/requisition"><span class="ico">📄</span> Requisitions</a>
    <% if (!"STAFF".equals(role)) { %>
    <a class="sb-link" href="<%= request.getContextPath() %>/approval"><span class="ico">✅</span> Approvals</a>
    <% } %>
    <a class="sb-link active" href="<%= request.getContextPath() %>/history"><span class="ico">📜</span> History</a>
    <div class="sb-spacer"></div>
    <div class="sb-user">
        <div class="nm"><%= user.getFullName() %></div>
        <div class="sb"><%= role %></div>
    </div>
    <a class="sb-link sb-logout" href="<%= request.getContextPath() %>/logout"><span class="ico">🚪</span> Logout</a>
</aside>

<!-- MAIN -->
<main class="pras-main">

    <div class="mb-3">
        <h5 class="fw-bold mb-1">📜 Requisition History</h5>
        <p style="color:#64748b; font-size:.83rem; margin:0">
            <% if ("STAFF".equals(role))
                   out.print("Your complete submission history");
               else if ("HOD".equals(role))
                   out.print("Complete history for " + user.getDepartmentName());
               else
                   out.print("Complete system history — All departments (excludes deleted)"); %>
        </p>
    </div>

    <!-- Status filter -->
    <div class="filter-bar">
        <label for="statusSel">Filter by Status:</label>
        <form method="get" action="<%= request.getContextPath() %>/history" style="display:inline">
            <select name="status" id="statusSel" onchange="this.form.submit()">
                <option value="ALL"          <%= (statusFilter == null || "ALL".equals(statusFilter)) ? "selected" : "" %>>All Statuses</option>
                <option value="Pending_HOD"         <%= "Pending_HOD".equals(statusFilter)         ? "selected" : "" %>>Pending HOD</option>
                <option value="HOD_Approved"        <%= "HOD_Approved".equals(statusFilter)        ? "selected" : "" %>>HOD Approved</option>
                <option value="Pending_Procurement" <%= "Pending_Procurement".equals(statusFilter) ? "selected" : "" %>>Pending Procurement</option>
                <option value="Approved"            <%= "Approved".equals(statusFilter)            ? "selected" : "" %>>Approved</option>
                <option value="Rejected"            <%= "Rejected".equals(statusFilter)            ? "selected" : "" %>>Rejected</option>
            </select>
        </form>
        <div class="filter-count"><%= count %> record(s)</div>
    </div>

    <!-- History table -->
    <div class="tbl-card">
        <div class="tbl-head">
            <h6>📋 Requisition Records</h6>
            <span style="font-size:.78rem; color:#64748b">Showing <%= count %> result(s)</span>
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
                        <th>Total Cost (KES)</th>
                        <th>Status</th>
                        <th>Submitted On</th>
                        <th>Last Updated</th>
                        <th>Detail</th>
                    </tr>
                </thead>
                <tbody>
                <%
                    if (history != null && !history.isEmpty()) {
                        for (RequisitionBean r : history) {
                            String sc3 = "sb ";
                            switch (r.getStatus()) {
                                case "Pending_HOD":         sc3 += "sb-ph";  break;
                                case "HOD_Approved":        sc3 += "sb-ha";  break;
                                case "Pending_Procurement": sc3 += "sb-pp";  break;
                                case "Approved":            sc3 += "sb-app"; break;
                                default:                    sc3 += "sb-rej";
                            }
                %>
                <tr>
                    <td style="color:#94a3b8;font-size:.78rem"><%= r.getRequisitionId() %></td>
                    <td><strong><%= r.getStaffName() %></strong></td>
                    <td style="font-size:.82rem;color:#64748b"><%= r.getDepartmentName() %></td>
                    <td><%= r.getItemName() %></td>
                    <td><%= r.getQuantity() %></td>
                    <td><strong><%= String.format("%,.2f", r.getTotalCost()) %></strong></td>
                    <td><span class="<%= sc3 %>"><%= r.getStatus().replace("_"," ") %></span></td>
                    <td style="font-size:.75rem;color:#94a3b8;white-space:nowrap">
                        <%= r.getCreatedDate() %>
                    </td>
                    <td style="font-size:.75rem;color:#94a3b8;white-space:nowrap">
                        <%= r.getUpdatedDate() %>
                    </td>
                    <td>
                        <a href="<%= request.getContextPath() %>/approval?id=<%= r.getRequisitionId() %>"
                           class="btn-view">View</a>
                    </td>
                </tr>
                <%      }
                    } else { %>
                <tr><td colspan="10">
                    <div class="empty">
                        <div class="ei">📭</div>
                        <div style="font-weight:600;color:#475569;font-size:.9rem">No records found</div>
                        <div style="font-size:.8rem">
                            <%= statusFilter != null && !"ALL".equals(statusFilter)
                                ? "No requisitions with status: " + statusFilter.replace("_"," ")
                                : "No requisition history available." %>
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
</body>
</html>