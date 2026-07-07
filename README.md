# FamCal

An open source interactive 12-month calendar application built with [Elm](https://elm-lang.org/), designed for electronic wall displays and touch screens.

![Elm](https://img.shields.io/badge/Elm-0.19.1-blue)
![License](https://img.shields.io/badge/License-ISC-green)

## Features

- **12-Month Year View**: Displays all months from January to December in a clean grid layout
- **Pure Date Math**: All date calculations (days in month, day of week, leap years) use algorithms—no external lookup tables
- **Interactive Detail View**: Tap/click any date to see detailed information including:
  - Day of the week
  - Day of year (1-365/366)
  - Days remaining in year
  - ISO week number
  - Leap year indicator
- **Touch Optimized**: Designed for touch screens with large tap targets and gesture support
- **Responsive Design**: Adapts from large wall displays to tablets and phones
- **Dark Theme**: Easy on the eyes, perfect for ambient wall displays
- **Fullscreen Support**: Double-tap to enter fullscreen kiosk mode

## Architecture

FamCal is built using **The Elm Architecture (TEA)**, a pattern for building web applications that consists of:

- **Model**: Application state (current year, selected date, today's date)
- **View**: Pure functions that render HTML from the model
- **Update**: Pure functions that handle messages and produce new state

### Date Math Algorithms

The calendar uses the following mathematical algorithms without relying on external date libraries:

1. **Leap Year Detection**: A year is a leap year if divisible by 4, except century years must also be divisible by 400
2. **Zeller's Congruence**: Calculates the day of the week for any given date
3. **Days in Month**: Returns 28-31 based on month, accounting for February in leap years

## Getting Started

### Prerequisites

- [Node.js](https://nodejs.org/) (v14 or higher)
- npm (comes with Node.js)

### Installation

```bash
# Clone the repository
git clone https://github.com/adamdb/famcal.git
cd famcal

# Install dependencies (including Elm compiler)
npm install

# Build the application
npm run build

# Open index.html in your browser
open index.html  # macOS
xdg-open index.html  # Linux
start index.html  # Windows
```

### Development

```bash
# Start the Elm reactor for development
npm start

# Then visit http://localhost:8000/src/Main.elm
```

### Production Build

```bash
# Build with optimizations (smaller file size, faster runtime)
npm run build:optimized
```

## Project Structure

```
famcal/
├── src/
│   └── Main.elm      # Main Elm application (Model, View, Update)
├── index.html        # HTML host page with CSS styling
├── elm.json          # Elm project configuration and dependencies
├── package.json      # npm scripts and dev dependencies
└── README.md         # This file
```

## Usage

### Navigation
- Use the **◀** and **▶** buttons to navigate between years
- Click/tap any day to view its details
- Tap anywhere to close the detail view
- Double-tap anywhere to enter fullscreen mode (useful for wall displays)

### Wall Display Setup

For optimal use as a wall calendar:

1. Open the application in a web browser
2. Double-tap to enter fullscreen mode
3. Consider using a kiosk browser or configuring auto-start on boot

## Technical Details

### Elm Packages Used

- `elm/browser`: Browser integration for Elm applications
- `elm/core`: Core Elm utilities (List, String, etc.)
- `elm/html`: HTML rendering
- `elm/time`: Time and date handling

### Browser Compatibility

- Modern browsers (Chrome, Firefox, Safari, Edge)
- Touch-enabled devices
- Raspberry Pi with Chromium (tested for wall display use)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the ISC License.
