// --------------------- REGEX VALIDATIONS ---------------------

const usernameRegex = /^emp\d{3}$/;
const passwordRegex = /^(?=.*[A-Z])(?=.*\d)(?=.*[^A-Za-z0-9]).{8,}$/;

// Validate registration form
function validateRegistrationForm() {
    const username = document.getElementById('username')?.value.trim();
    const password = document.getElementById('password')?.value;
    const empId = document.getElementById('empId')?.value.trim();
    const name = document.getElementById('name')?.value.trim();

    if (!username || !password || !empId || !name) {
        alert("All fields are required.");
        return false;
    }

    if (!usernameRegex.test(empId) || empId !== username) {
        alert("Employee ID/Username must match and follow format emp### (e.g., emp001).");
        return false;
    }

    if (!passwordRegex.test(password)) {
        alert("Password must be at least 8 characters and include 1 uppercase letter, 1 digit, and 1 special character.");
        return false;
    }

    if (name.length < 2) {
        alert("Enter a valid name.");
        return false;
    }

    return true;
}

// Validate login form
function validateLoginForm() {
    const u = document.getElementById('loginUsername')?.value.trim();
    const p = document.getElementById('loginPassword')?.value;

    if (!u || !p) {
        alert("Enter both username and password.");
        return false;
    }
    return true;
}

// Validate leave form
function validateLeaveForm() {
    const s = document.getElementById('startDate')?.value;
    const e = document.getElementById('endDate')?.value;

    if (!s || !e) {
        alert("Select both start and end dates.");
        return false;
    }

    const sd = new Date(s);
    const ed = new Date(e);

    if (ed < sd) {
        alert("End date cannot be before start date.");
        return false;
    }

    // Warn if weekend selected
    if (sd.getDay() === 0 || sd.getDay() === 6 || ed.getDay() === 6 || ed.getDay() === 0) {
        if (!confirm("Selected date includes weekend. Do you still want to continue?")) {
            return false;
        }
    }

    return true;
}
/* js/app.js */

function showToast(message) {
    // 1. Check if an existing toast is present and remove it
    const existingToast = document.querySelector('.notification');
    if (existingToast) {
        existingToast.remove();
    }

    // 2. Create the new toast/notification element
    const toast = document.createElement('div');
    // The 'notification' class uses the styling defined in adminDashboard.jsp
    toast.className = 'notification'; 
    toast.textContent = message;

    // 3. Insert the toast message at the top of the body
    const body = document.body;
    // Insert before the first child, ensuring it's at the very top
    body.insertBefore(toast, body.firstChild); 

    // 4. Automatically remove the toast after 4 seconds
    setTimeout(() => {
        toast.style.opacity = 0;
        // Wait for fade-out transition to complete (if any)
        setTimeout(() => toast.remove(), 500); 
    }, 4000);
}

// Add this function to your project's js/app.js file.
// --------------------- TOAST MESSAGE HELPER ---------------------
function showToast(message) {
    if (!message) return;
    alert(message);
}

// --------------------- DATEPICKER INITIALIZATION ---------------------
function initFlatpickrDisableWeekendsAndHolidays(year, month) {
    fetch('/WorkSync3/api/holidays?year=' + year + '&month=' + month)
        .then(r => r.json())
        .then(holidays => {
            const holidayDates = holidays.map(d => new Date(d));
            flatpickr("#startDate", {
                dateFormat: "Y-m-d",
                disable: [
                    date => (date.getDay() === 0 || date.getDay() === 6),
                    ...holidayDates
                ],
                onChange: handleAutoEnd
            });

            flatpickr("#endDate", {
                dateFormat: "Y-m-d",
                disable: [
                    date => (date.getDay() === 0 || date.getDay() === 6),
                    ...holidayDates
                ]
            });
        });
}

// --------------------- AUTO END DATE FOR MATERNITY/PATERNITY ---------------------
function handleAutoEnd() {
    const type = document.getElementById('leaveType')?.value;
    const fpStart = document.getElementById('startDate')?._flatpickr;
    if (!fpStart || !fpStart.selectedDates.length) return;

    const start = fpStart.selectedDates[0];
    const end = new Date(start);

    if (type === 'MATERNITY') {
        end.setDate(end.getDate() + 180 - 1);
    } else if (type === 'PATERNITY') {
        end.setDate(end.getDate() + 15 - 1);
    } else {
        return;
    }

    document.getElementById('endDate')._flatpickr.setDate(end, true);
}

document.addEventListener('DOMContentLoaded', function () {
    const now = new Date();
    initFlatpickrDisableWeekendsAndHolidays(now.getFullYear(), now.getMonth() + 1);
});
