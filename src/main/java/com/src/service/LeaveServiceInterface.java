package com.src.service;

import java.util.List;

import com.src.model.Leave;

public interface LeaveServiceInterface {
	boolean applyLeave(Leave leave);
	public List<Leave> getAllLeaves();
	public List<Leave> getLeavesByUser(int userId);
	public int updateStatus(int id, String status);
	  
	  
}