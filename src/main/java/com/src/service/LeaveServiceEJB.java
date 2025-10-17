package com.src.service;

import java.time.LocalDate;

import com.src.dao.LeaveDaoImpl;
import com.src.model.Leave;

import jakarta.ejb.Stateless;

// The @Stateless annotation marks this class as a Stateless Session Bean, 
// the component that holds your business logic.
// It implements the Local interface created above.
@Stateless
public class LeaveServiceEJB implements LeaveServiceLocal {
    
    // In a real EJB environment, you would inject the DAO here, but we will 
    // keep direct instantiation for simplicity given the provided project structure.
    private final LeaveDaoImpl leaveDao = new LeaveDaoImpl(); 

    @Override
    public boolean isLeaveApplicationOverlapping(String empId, LocalDate start, LocalDate end) {
        // This is where the core logic of checking for PENDING/APPROVED leaves would live.
        // Assuming LeaveDaoImpl.isLeaveAlreadyApplied checks for overlaps against PENDING and APPROVED leaves:
        // *** You must ensure your DAO method checks for status NOT IN ('REJECTED') ***
        return leaveDao.isLeaveAlreadyApplied(empId, start, end); 
    }

    @Override
    public boolean applyLeave(Leave leave) {
        // Delegate the actual persistence to the DAO layer
        return leaveDao.applyLeave(leave);
    }
    
    // NOTE: Implement all other business logic methods here...
}
