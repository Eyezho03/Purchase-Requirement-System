package model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * RequisitionBean — represents one purchase requisition row.
 *
 * STATUS FLOW:
 *   Pending_HOD  →  HOD_Approved  →  Pending_Procurement  →  Approved / Rejected
 */
public class RequisitionBean implements Serializable {

    private static final long serialVersionUID = 2002L;

    // ── Fields ────────────────────────────────────────────────────────────────
    private int       requisitionId;
    private int       staffId;
    private String    staffName;       // from JOIN with staff table
    private int       departmentId;
    private String    departmentName;  // from JOIN with department table
    private String    itemName;
    private int       quantity;
    private double    unitCost;
    private double    totalCost;
    private String    purpose;
    private String    status;
    /*
     * Status values:
     *   Pending_HOD         – new, waiting for HOD
     *   HOD_Approved        – HOD approved, routed to Procurement Officer
     *   Pending_Procurement – explicitly at Procurement Officer stage
     *   Approved            – fully approved
     *   Rejected            – rejected
     */
    private int       isDeleted;
    private Timestamp createdDate;
    private Timestamp updatedDate;

    public RequisitionBean() {}

    // ── Getters ───────────────────────────────────────────────────────────────
    public int       getRequisitionId()  { return requisitionId; }
    public int       getStaffId()        { return staffId; }
    public String    getStaffName()      { return staffName; }
    public int       getDepartmentId()   { return departmentId; }
    public String    getDepartmentName() { return departmentName; }
    public String    getItemName()       { return itemName; }
    public int       getQuantity()       { return quantity; }
    public double    getUnitCost()       { return unitCost; }
    public double    getTotalCost()      { return totalCost; }
    public String    getPurpose()        { return purpose; }
    public String    getStatus()         { return status; }
    public int       getIsDeleted()      { return isDeleted; }
    public Timestamp getCreatedDate()    { return createdDate; }
    public Timestamp getUpdatedDate()    { return updatedDate; }

    // ── Setters ───────────────────────────────────────────────────────────────
    public void setRequisitionId(int id)              { this.requisitionId = id; }
    public void setStaffId(int s)                     { this.staffId = s; }
    public void setStaffName(String s)                { this.staffName = s; }
    public void setDepartmentId(int d)                { this.departmentId = d; }
    public void setDepartmentName(String d)           { this.departmentName = d; }
    public void setItemName(String i)                 { this.itemName = i; }
    public void setQuantity(int q)                    { this.quantity = q; }
    public void setUnitCost(double u)                 { this.unitCost = u; }
    public void setTotalCost(double t)                { this.totalCost = t; }
    public void setPurpose(String p)                  { this.purpose = p; }
    public void setStatus(String s)                   { this.status = s; }
    public void setIsDeleted(int d)                   { this.isDeleted = d; }
    public void setCreatedDate(Timestamp t)           { this.createdDate = t; }
    public void setUpdatedDate(Timestamp t)           { this.updatedDate = t; }

    /** Returns true only when status is one of the two "pending" states. */
    public boolean isPending() {
        return "Pending_HOD".equals(status) || "Pending_Procurement".equals(status);
    }
    public boolean isApproved()    { return "Approved".equals(status); }
    public boolean isRejected()    { return "Rejected".equals(status); }
    public boolean isHODApproved() { return "HOD_Approved".equals(status); }
}