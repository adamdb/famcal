// FamCal - JavaScript fallback implementation
// This mirrors the Elm implementation for demo purposes when Elm compiler is unavailable
// The production build should use the compiled Elm (main.js from `npm run build`)

(function() {
    'use strict';

    // ==========================================
    // Model
    // ==========================================
    
    const state = {
        currentYear: new Date().getFullYear(),
        selectedDate: null,
        today: {
            year: new Date().getFullYear(),
            month: new Date().getMonth() + 1,
            day: new Date().getDate()
        }
    };

    // ==========================================
    // Date Math Utilities (matching Elm implementation)
    // ==========================================

    function isLeapYear(year) {
        return (year % 4 === 0) && ((year % 100 !== 0) || (year % 400 === 0));
    }

    function daysInMonth(year, month) {
        const days = [0, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
        if (month === 2 && isLeapYear(year)) {
            return 29;
        }
        return days[month];
    }

    // Zeller's congruence - same algorithm as Elm
    function dayOfWeek(year, month, day) {
        let adjustedMonth = month;
        let adjustedYear = year;
        
        if (month < 3) {
            adjustedMonth = month + 12;
            adjustedYear = year - 1;
        }

        const q = day;
        const m = adjustedMonth;
        const k = adjustedYear % 100;
        const j = Math.floor(adjustedYear / 100);

        let h = (q + Math.floor(13 * (m + 1) / 5) + k + Math.floor(k / 4) + Math.floor(j / 4) - 2 * j) % 7;
        if (h < 0) h += 7;

        return (h + 6) % 7; // Convert to 0 = Sunday
    }

    function firstDayOfMonth(year, month) {
        return dayOfWeek(year, month, 1);
    }

    const monthNames = ['', 'January', 'February', 'March', 'April', 'May', 'June',
                        'July', 'August', 'September', 'October', 'November', 'December'];
    
    const dayNames = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    const fullDayNames = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

    function calculateDayOfYear(year, month, day) {
        let total = 0;
        for (let m = 1; m < month; m++) {
            total += daysInMonth(year, m);
        }
        return total + day;
    }

    function daysInYear(year) {
        return isLeapYear(year) ? 366 : 365;
    }

    function calculateWeekNumber(year, month, day) {
        const dayOfYear = calculateDayOfYear(year, month, day);
        const dow = dayOfWeek(year, month, day);
        const mondayBasedDow = dow === 0 ? 6 : dow - 1;
        const thursdayOffset = 3 - mondayBasedDow;
        const thursdayDayOfYear = dayOfYear + thursdayOffset;
        return Math.floor((thursdayDayOfYear - 1) / 7) + 1;
    }

    function ordinalSuffix(n) {
        const lastTwo = n % 100;
        const lastOne = n % 10;
        if (lastTwo >= 11 && lastTwo <= 13) return 'th';
        switch (lastOne) {
            case 1: return 'st';
            case 2: return 'nd';
            case 3: return 'rd';
            default: return 'th';
        }
    }

    function isSameDate(d1, d2) {
        return d1.year === d2.year && d1.month === d2.month && d1.day === d2.day;
    }

    // ==========================================
    // View Functions
    // ==========================================

    function render() {
        const app = document.getElementById('elm-app');
        app.innerHTML = `
            <div class="calendar-app">
                ${renderHeader()}
                ${renderYearCalendar()}
                ${renderDetailOverlay()}
            </div>
        `;
        attachEventListeners();
    }

    function renderHeader() {
        return `
            <header class="calendar-header">
                <button class="nav-button" data-action="prev-year">◀</button>
                <h1>${state.currentYear}</h1>
                <button class="nav-button" data-action="next-year">▶</button>
            </header>
        `;
    }

    function renderYearCalendar() {
        let html = '<div class="year-calendar">';
        for (let month = 1; month <= 12; month++) {
            html += renderMonth(month);
        }
        html += '</div>';
        return html;
    }

    function renderMonth(month) {
        return `
            <div class="month-container">
                <div class="month-header">${monthNames[month]}</div>
                ${renderWeekdayHeader()}
                ${renderMonthGrid(month)}
            </div>
        `;
    }

    function renderWeekdayHeader() {
        return `
            <div class="weekday-header">
                ${dayNames.map(d => `<div class="weekday">${d}</div>`).join('')}
            </div>
        `;
    }

    function renderMonthGrid(month) {
        const firstDay = firstDayOfMonth(state.currentYear, month);
        const totalDays = daysInMonth(state.currentYear, month);
        
        let html = '<div class="month-grid">';
        
        // Leading padding
        for (let i = 0; i < firstDay; i++) {
            html += '<div class="day empty"></div>';
        }
        
        // Actual days
        for (let day = 1; day <= totalDays; day++) {
            const date = { year: state.currentYear, month, day };
            const isToday = isSameDate(date, state.today);
            const isSelected = state.selectedDate && isSameDate(date, state.selectedDate);
            const dow = dayOfWeek(state.currentYear, month, day);
            const isWeekend = dow === 0 || dow === 6;
            
            let classes = ['day'];
            if (isToday) classes.push('today');
            if (isSelected) classes.push('selected');
            if (isWeekend) classes.push('weekend');
            
            html += `<div class="${classes.join(' ')}" data-date="${state.currentYear}-${month}-${day}">${day}</div>`;
        }
        
        // Trailing padding
        const totalCells = 42;
        const trailingCount = totalCells - firstDay - totalDays;
        for (let i = 0; i < trailingCount; i++) {
            html += '<div class="day empty"></div>';
        }
        
        html += '</div>';
        return html;
    }

    function renderDetailOverlay() {
        if (!state.selectedDate) return '';
        
        const date = state.selectedDate;
        const dow = dayOfWeek(date.year, date.month, date.day);
        const dayOfYear = calculateDayOfYear(date.year, date.month, date.day);
        const daysRemaining = daysInYear(date.year) - dayOfYear;
        const weekNumber = calculateWeekNumber(date.year, date.month, date.day);
        
        return `
            <div class="detail-overlay" data-action="close-detail">
                <div class="detail-card">
                    <div class="detail-header">
                        <span class="detail-day-name">${fullDayNames[dow]}</span>
                        <button class="close-button" data-action="close-detail">×</button>
                    </div>
                    <div class="detail-date">
                        <span class="detail-month">${monthNames[date.month]}</span>
                        <span class="detail-day-number">${date.day}${ordinalSuffix(date.day)}</span>
                        <span class="detail-year">${date.year}</span>
                    </div>
                    <div class="detail-info">
                        <div class="info-row">
                            <span class="info-label">Day of Year:</span>
                            <span class="info-value">${dayOfYear}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Days Remaining:</span>
                            <span class="info-value">${daysRemaining}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Week Number:</span>
                            <span class="info-value">${weekNumber}</span>
                        </div>
                        <div class="info-row">
                            <span class="info-label">Leap Year:</span>
                            <span class="info-value">${isLeapYear(date.year) ? 'Yes' : 'No'}</span>
                        </div>
                    </div>
                    <div class="detail-footer">Tap anywhere to close</div>
                </div>
            </div>
        `;
    }

    // ==========================================
    // Event Handling
    // ==========================================

    function attachEventListeners() {
        document.querySelectorAll('[data-action="prev-year"]').forEach(el => {
            el.addEventListener('click', () => {
                state.currentYear--;
                render();
            });
        });

        document.querySelectorAll('[data-action="next-year"]').forEach(el => {
            el.addEventListener('click', () => {
                state.currentYear++;
                render();
            });
        });

        document.querySelectorAll('[data-action="close-detail"]').forEach(el => {
            el.addEventListener('click', () => {
                state.selectedDate = null;
                render();
            });
        });

        document.querySelectorAll('.day:not(.empty)').forEach(el => {
            el.addEventListener('click', (e) => {
                e.stopPropagation();
                const [year, month, day] = el.dataset.date.split('-').map(Number);
                state.selectedDate = { year, month, day };
                render();
            });
        });
    }

    // ==========================================
    // Initialize
    // ==========================================

    // Update today's date every minute
    setInterval(() => {
        const now = new Date();
        state.today = {
            year: now.getFullYear(),
            month: now.getMonth() + 1,
            day: now.getDate()
        };
        render();
    }, 60000);

    // Initial render
    document.addEventListener('DOMContentLoaded', render);

    // Also render immediately if DOM is already ready
    if (document.readyState !== 'loading') {
        render();
    }
})();
