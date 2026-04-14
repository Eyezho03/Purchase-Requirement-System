package model;

import java.io.Serializable;
import java.sql.Timestamp;

/**
 * ApprovalBean — one approval/rejection record in the audit trail.
 */
public class ApprovalBean implements Serializable {

    private static final long serialVersionUID = 2003L;

    private int       approvalId;
    private int       requisitionId;
    private int       approverId;
    private String    approverName;      // from JOIN with staff
    private String    decision;          // "Approved" or "Rejected"
    private String    comment;
    private String    approvalStage;     // "HOD" or "Procurement Officer"
    private Timestamp approvalDate;

    public ApprovalBean() {}

    // Getters
    public int       getApprovalId()     { return approvalId; }
    public int       getRequisitionId()  { return requisitionId; }
    public int       getApproverId()     { return approverId; }
    public String    getApproverName()   { return approverName; }
    public String    getDecision()       { return decision; }
    public String    getComment()        { return comment; }
    public String    getApprovalStage()  { return approvalStage; }
    public Timestamp getApprovalDate()   { return approvalDate; }

    // Setters
    public void setApprovalId(int id)                   { this.approvalId = id; }
    public void setRequisitionId(int r)                 { this.requisitionId = r; }
    public void setApproverId(int a)                    { this.approverId = a; }
    public void setApproverName(String n)               { this.approverName = n; }
    public void setDecision(String d)                   { this.decision = d; }
    public void setComment(String c)                    { this.comment = c; }
    public void setApprovalStage(String s)              { this.approvalStage = s; }
    public void setApprovalDate(Timestamp t)            { this.approvalDate = t; }

    public boolean isApproved() { return "Approved".equals(decision); }
}