package com.src.model;

import java.time.LocalDate;

import javax.xml.bind.annotation.XmlRootElement;

@XmlRootElement
public class User {
    private String empId;
    private String name;
    private String username;
    private String password;
    private String role;
    private int monthlyLeaves;
    private LocalDate joiningDate;
    private int baseSalary;
    private int deductionPerLeave;

    // getters/setters
    public String getEmpId() { return empId; }
    public void setEmpId(String empId) { this.empId = empId; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public int getMonthlyLeaves() { return monthlyLeaves; }
    public void setMonthlyLeaves(int monthlyLeaves) { this.monthlyLeaves = monthlyLeaves; }

    public LocalDate getJoiningDate() { return joiningDate; }
    public void setJoiningDate(LocalDate joiningDate) { this.joiningDate = joiningDate; }

    public int getBaseSalary() { return baseSalary; }
    public void setBaseSalary(int baseSalary) { this.baseSalary = baseSalary; }

    public int getDeductionPerLeave() { return deductionPerLeave; }
    public void setDeductionPerLeave(int deductionPerLeave) { this.deductionPerLeave = deductionPerLeave; }
}