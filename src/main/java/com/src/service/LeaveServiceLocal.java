package com.src.service;

import java.time.LocalDate;

import com.src.model.Leave;

import jakarta.ejb.Local; 

@Local
public interface LeaveServiceLocal {
    /**
     * Checks if a leave application overlaps with any existing non-rejected leave for the employee.
     * @param empId The employee ID.
     * @param start The start date of the new leave.
     * @param end The end date of the new leave.
     * @return True if an overlap is found, false otherwise.
     */
    boolean isLeaveApplicationOverlapping(String empId, LocalDate start, LocalDate end);
    
    /**
     * Applies a new leave request.
     * @param leave The leave object to persist.
     * @return True if successful, false otherwise.
     */
    boolean applyLeave(Leave leave);
    
    // NOTE: You would add all other business methods from your old LeaveService here (e.g., getLeaves(), calculateDeductions())
}
