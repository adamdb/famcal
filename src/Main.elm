module Main exposing (main)

{-| FamCal - An interactive 12-month calendar for electronic wall displays.

This module implements The Elm Architecture (TEA) with:
- Model: Application state including current year and selected date
- View: Renders the calendar grid and detail view
- Update: Handles user interactions

Date math is calculated without external lookups using algorithms for:
- Days in month (accounting for leap years)
- Day of week for any date (Zeller's congruence)

-}

import Browser
import Html exposing (..)
import Html.Attributes exposing (..)
import Html.Events exposing (onClick)
import Task
import Time


-- MAIN


main : Program () Model Msg
main =
    Browser.element
        { init = init
        , update = update
        , subscriptions = subscriptions
        , view = view
        }



-- MODEL


type alias Date =
    { year : Int
    , month : Int
    , day : Int
    }


type alias Model =
    { currentYear : Int
    , currentMonth : Int
    , currentDay : Int
    , selectedDate : Maybe Date
    , today : Maybe Date
    }


init : () -> ( Model, Cmd Msg )
init _ =
    ( { currentYear = 2026
      , currentMonth = 1
      , currentDay = 1
      , selectedDate = Nothing
      , today = Nothing
      }
    , Task.perform GotTime Time.now
    )



-- UPDATE


type Msg
    = SelectDate Date
    | CloseDetail
    | GotTime Time.Posix
    | NextYear
    | PrevYear


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        SelectDate date ->
            ( { model | selectedDate = Just date }, Cmd.none )

        CloseDetail ->
            ( { model | selectedDate = Nothing }, Cmd.none )

        GotTime posix ->
            let
                -- Extract current date from Posix time
                -- Using UTC for simplicity
                year =
                    Time.toYear Time.utc posix

                month =
                    monthToInt (Time.toMonth Time.utc posix)

                day =
                    Time.toDay Time.utc posix
            in
            ( { model
                | currentYear = year
                , currentMonth = month
                , currentDay = day
                , today = Just { year = year, month = month, day = day }
              }
            , Cmd.none
            )

        NextYear ->
            ( { model | currentYear = model.currentYear + 1 }, Cmd.none )

        PrevYear ->
            ( { model | currentYear = model.currentYear - 1 }, Cmd.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    Sub.none



-- DATE MATH UTILITIES


{-| Convert Time.Month to Int (1-12)
-}
monthToInt : Time.Month -> Int
monthToInt month =
    case month of
        Time.Jan -> 1
        Time.Feb -> 2
        Time.Mar -> 3
        Time.Apr -> 4
        Time.May -> 5
        Time.Jun -> 6
        Time.Jul -> 7
        Time.Aug -> 8
        Time.Sep -> 9
        Time.Oct -> 10
        Time.Nov -> 11
        Time.Dec -> 12


{-| Check if a year is a leap year.
A year is a leap year if:
- Divisible by 4 AND
- (Not divisible by 100 OR divisible by 400)
-}
isLeapYear : Int -> Bool
isLeapYear year =
    (modBy 4 year == 0) && ((modBy 100 year /= 0) || (modBy 400 year == 0))


{-| Get the number of days in a month for a given year.
-}
daysInMonth : Int -> Int -> Int
daysInMonth year month =
    case month of
        1 -> 31  -- January
        2 -> if isLeapYear year then 29 else 28  -- February
        3 -> 31  -- March
        4 -> 30  -- April
        5 -> 31  -- May
        6 -> 30  -- June
        7 -> 31  -- July
        8 -> 31  -- August
        9 -> 30  -- September
        10 -> 31 -- October
        11 -> 30 -- November
        12 -> 31 -- December
        _ -> 0


{-| Calculate the day of the week for any date using Zeller's congruence.
Returns 0 = Sunday, 1 = Monday, ..., 6 = Saturday
-}
dayOfWeek : Int -> Int -> Int -> Int
dayOfWeek year month day =
    let
        -- Adjust month and year for Zeller's formula
        -- January and February are treated as months 13 and 14 of the previous year
        ( adjustedMonth, adjustedYear ) =
            if month < 3 then
                ( month + 12, year - 1 )
            else
                ( month, year )

        q = day
        m = adjustedMonth
        k = modBy 100 adjustedYear
        j = adjustedYear // 100

        -- Zeller's congruence formula for Gregorian calendar
        h = modBy 7 (q + (13 * (m + 1) // 5) + k + (k // 4) + (j // 4) - 2 * j)

        -- Convert from Zeller's output (0 = Saturday) to standard (0 = Sunday)
        dayNum = modBy 7 (h + 6)
    in
    dayNum


{-| Get the day of week for the first day of a month (0 = Sunday)
-}
firstDayOfMonth : Int -> Int -> Int
firstDayOfMonth year month =
    dayOfWeek year month 1


{-| Get month name from month number
-}
monthName : Int -> String
monthName month =
    case month of
        1 -> "January"
        2 -> "February"
        3 -> "March"
        4 -> "April"
        5 -> "May"
        6 -> "June"
        7 -> "July"
        8 -> "August"
        9 -> "September"
        10 -> "October"
        11 -> "November"
        12 -> "December"
        _ -> ""


{-| Get short day name from day number (0 = Sunday)
-}
dayName : Int -> String
dayName day =
    case day of
        0 -> "Sun"
        1 -> "Mon"
        2 -> "Tue"
        3 -> "Wed"
        4 -> "Thu"
        5 -> "Fri"
        6 -> "Sat"
        _ -> ""


{-| Get full day name from day number (0 = Sunday)
-}
fullDayName : Int -> String
fullDayName day =
    case day of
        0 -> "Sunday"
        1 -> "Monday"
        2 -> "Tuesday"
        3 -> "Wednesday"
        4 -> "Thursday"
        5 -> "Friday"
        6 -> "Saturday"
        _ -> ""


{-| Generate list of day numbers for a month grid.
Includes padding for days before the first and after the last.
Returns list of Maybe Int (Nothing for padding, Just day for actual days)
-}
monthDays : Int -> Int -> List (Maybe Int)
monthDays year month =
    let
        firstDay = firstDayOfMonth year month
        totalDays = daysInMonth year month
        
        -- Padding before first day
        leadingPadding = List.repeat firstDay Nothing
        
        -- Actual days
        actualDays = List.map Just (List.range 1 totalDays)
        
        -- Calculate trailing padding to complete the grid (6 rows of 7 days)
        totalCells = 42  -- 6 weeks * 7 days
        trailingCount = totalCells - firstDay - totalDays
        trailingPadding = List.repeat trailingCount Nothing
    in
    leadingPadding ++ actualDays ++ trailingPadding


{-| Check if two dates are the same
-}
isSameDate : Date -> Date -> Bool
isSameDate d1 d2 =
    d1.year == d2.year && d1.month == d2.month && d1.day == d2.day


{-| Get ordinal suffix for a day number (1st, 2nd, 3rd, etc.)
-}
ordinalSuffix : Int -> String
ordinalSuffix n =
    let
        lastTwo = modBy 100 n
        lastOne = modBy 10 n
    in
    if lastTwo >= 11 && lastTwo <= 13 then
        "th"
    else
        case lastOne of
            1 -> "st"
            2 -> "nd"
            3 -> "rd"
            _ -> "th"



-- VIEW


view : Model -> Html Msg
view model =
    div [ class "calendar-app" ]
        [ viewHeader model
        , viewYearCalendar model
        , viewDetailOverlay model
        ]


viewHeader : Model -> Html Msg
viewHeader model =
    header [ class "calendar-header" ]
        [ button [ class "nav-button", onClick PrevYear ] [ text "◀" ]
        , h1 [] [ text (String.fromInt model.currentYear) ]
        , button [ class "nav-button", onClick NextYear ] [ text "▶" ]
        ]


viewYearCalendar : Model -> Html Msg
viewYearCalendar model =
    div [ class "year-calendar" ]
        (List.map (viewMonth model) (List.range 1 12))


viewMonth : Model -> Int -> Html Msg
viewMonth model month =
    div [ class "month-container" ]
        [ div [ class "month-header" ] [ text (monthName month) ]
        , viewWeekdayHeader
        , viewMonthGrid model month
        ]


viewWeekdayHeader : Html Msg
viewWeekdayHeader =
    div [ class "weekday-header" ]
        (List.map (\d -> div [ class "weekday" ] [ text (dayName d) ]) (List.range 0 6))


viewMonthGrid : Model -> Int -> Html Msg
viewMonthGrid model month =
    let
        days = monthDays model.currentYear month
    in
    div [ class "month-grid" ]
        (List.map (viewDay model month) days)


viewDay : Model -> Int -> Maybe Int -> Html Msg
viewDay model month maybeDay =
    case maybeDay of
        Nothing ->
            div [ class "day empty" ] []

        Just day ->
            let
                date = { year = model.currentYear, month = month, day = day }
                
                isToday =
                    case model.today of
                        Just t -> isSameDate date t
                        Nothing -> False

                isSelected =
                    case model.selectedDate of
                        Just s -> isSameDate date s
                        Nothing -> False

                dayClass =
                    "day"
                        ++ (if isToday then " today" else "")
                        ++ (if isSelected then " selected" else "")
                
                dow = dayOfWeek model.currentYear month day
                isWeekend = dow == 0 || dow == 6
                
                finalClass =
                    dayClass ++ (if isWeekend then " weekend" else "")
            in
            div
                [ class finalClass
                , onClick (SelectDate date)
                ]
                [ text (String.fromInt day) ]


viewDetailOverlay : Model -> Html Msg
viewDetailOverlay model =
    case model.selectedDate of
        Nothing ->
            text ""

        Just date ->
            let
                dow = dayOfWeek date.year date.month date.day
                dayOfYear = calculateDayOfYear date.year date.month date.day
                daysRemaining = daysInYear date.year - dayOfYear
                weekNumber = calculateWeekNumber date.year date.month date.day
            in
            div [ class "detail-overlay", onClick CloseDetail ]
                [ div [ class "detail-card", onClick CloseDetail ]
                    [ div [ class "detail-header" ]
                        [ span [ class "detail-day-name" ] [ text (fullDayName dow) ]
                        , button [ class "close-button", onClick CloseDetail ] [ text "×" ]
                        ]
                    , div [ class "detail-date" ]
                        [ span [ class "detail-month" ] [ text (monthName date.month) ]
                        , span [ class "detail-day-number" ] 
                            [ text (String.fromInt date.day ++ ordinalSuffix date.day) ]
                        , span [ class "detail-year" ] [ text (String.fromInt date.year) ]
                        ]
                    , div [ class "detail-info" ]
                        [ div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Day of Year:" ]
                            , span [ class "info-value" ] [ text (String.fromInt dayOfYear) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Days Remaining:" ]
                            , span [ class "info-value" ] [ text (String.fromInt daysRemaining) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Week Number:" ]
                            , span [ class "info-value" ] [ text (String.fromInt weekNumber) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Leap Year:" ]
                            , span [ class "info-value" ] 
                                [ text (if isLeapYear date.year then "Yes" else "No") ]
                            ]
                        ]
                    , div [ class "detail-footer" ]
                        [ text "Tap anywhere to close" ]
                    ]
                ]


{-| Calculate day of year (1-365/366)
-}
calculateDayOfYear : Int -> Int -> Int -> Int
calculateDayOfYear year month day =
    let
        daysBeforeMonth =
            List.sum (List.map (daysInMonth year) (List.range 1 (month - 1)))
    in
    daysBeforeMonth + day


{-| Calculate total days in year
-}
daysInYear : Int -> Int
daysInYear year =
    if isLeapYear year then 366 else 365


{-| Calculate ISO week number
-}
calculateWeekNumber : Int -> Int -> Int -> Int
calculateWeekNumber year month day =
    let
        dayOfYear = calculateDayOfYear year month day
        dow = dayOfWeek year month day
        -- Adjust so Monday = 0
        mondayBasedDow = if dow == 0 then 6 else dow - 1
        -- Find the Thursday of the current week
        thursdayOffset = 3 - mondayBasedDow
        thursdayDayOfYear = dayOfYear + thursdayOffset
    in
    ((thursdayDayOfYear - 1) // 7) + 1
