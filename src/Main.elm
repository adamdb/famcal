module Main exposing (main)

{-| FamCal - An interactive 12-month calendar for electronic wall displays.

This module implements The Elm Architecture (TEA) with:
- Model: Application state including current year and selected date
- View: Renders the calendar grid and detail view
- Update: Handles user interactions

Uses:
- elm/time for current time detection and timezone handling
- justinmimbs/date for robust date math and calendar calculations

-}

import Browser
import Date exposing (Date)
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


type alias Model =
    { currentYear : Int
    , selectedDate : Maybe Date
    , today : Maybe Date
    , zone : Time.Zone
    }


init : () -> ( Model, Cmd Msg )
init _ =
    ( { currentYear = 2026
      , selectedDate = Nothing
      , today = Nothing
      , zone = Time.utc
      }
    , Task.perform GotZone Time.here
    )



-- UPDATE


type Msg
    = SelectDate Date
    | CloseDetail
    | GotZone Time.Zone
    | GotTime Time.Posix
    | Tick Time.Posix
    | NextYear
    | PrevYear


update : Msg -> Model -> ( Model, Cmd Msg )
update msg model =
    case msg of
        SelectDate date ->
            ( { model | selectedDate = Just date }, Cmd.none )

        CloseDetail ->
            ( { model | selectedDate = Nothing }, Cmd.none )

        GotZone zone ->
            ( { model | zone = zone }
            , Task.perform GotTime Time.now
            )

        GotTime posix ->
            let
                -- Use justinmimbs/date to convert Posix to Date
                todayDate =
                    Date.fromPosix model.zone posix

                year =
                    Date.year todayDate
            in
            ( { model
                | currentYear = year
                , today = Just todayDate
              }
            , Cmd.none
            )

        Tick posix ->
            let
                todayDate =
                    Date.fromPosix model.zone posix
            in
            ( { model | today = Just todayDate }
            , Cmd.none
            )

        NextYear ->
            ( { model | currentYear = model.currentYear + 1 }, Cmd.none )

        PrevYear ->
            ( { model | currentYear = model.currentYear - 1 }, Cmd.none )



-- SUBSCRIPTIONS


subscriptions : Model -> Sub Msg
subscriptions _ =
    -- Update every minute to keep "today" indicator accurate
    Time.every (60 * 1000) Tick



-- DATE UTILITIES using justinmimbs/date


{-| Get the number of days in a month using Date library.
-}
daysInMonth : Int -> Time.Month -> Int
daysInMonth year month =
    let
        -- Create date for first of the month
        firstOfMonth =
            Date.fromCalendarDate year month 1

        -- Create date for first of next month
        nextMonth =
            Date.add Date.Months 1 firstOfMonth

        -- Difference gives days in month
    in
    Date.diff Date.Days firstOfMonth nextMonth


{-| Get the weekday for the first day of a month (0 = Sunday).
-}
firstDayOfMonth : Int -> Time.Month -> Int
firstDayOfMonth year month =
    let
        firstDay =
            Date.fromCalendarDate year month 1
    in
    weekdayToInt (Date.weekday firstDay)


{-| Convert Date.Weekday to Int (0 = Sunday, for calendar grid).
-}
weekdayToInt : Time.Weekday -> Int
weekdayToInt weekday =
    case weekday of
        Time.Sun -> 0
        Time.Mon -> 1
        Time.Tue -> 2
        Time.Wed -> 3
        Time.Thu -> 4
        Time.Fri -> 5
        Time.Sat -> 6


{-| Get short day name from weekday number.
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


{-| Get full day name from weekday number.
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


{-| Month number to Time.Month.
-}
intToMonth : Int -> Time.Month
intToMonth m =
    case m of
        1 -> Time.Jan
        2 -> Time.Feb
        3 -> Time.Mar
        4 -> Time.Apr
        5 -> Time.May
        6 -> Time.Jun
        7 -> Time.Jul
        8 -> Time.Aug
        9 -> Time.Sep
        10 -> Time.Oct
        11 -> Time.Nov
        _ -> Time.Dec


{-| Month name from month number.
-}
monthName : Int -> String
monthName m =
    case m of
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


{-| Generate list of day numbers for a month grid.
-}
monthDays : Int -> Int -> List (Maybe Int)
monthDays year monthNum =
    let
        month =
            intToMonth monthNum

        firstDay =
            firstDayOfMonth year month

        totalDays =
            daysInMonth year month

        leadingPadding =
            List.repeat firstDay Nothing

        actualDays =
            List.map Just (List.range 1 totalDays)

        totalCells =
            42

        trailingCount =
            totalCells - firstDay - totalDays

        trailingPadding =
            List.repeat trailingCount Nothing
    in
    leadingPadding ++ actualDays ++ trailingPadding


{-| Check if two dates are the same.
-}
isSameDate : Date -> Date -> Bool
isSameDate d1 d2 =
    Date.compare d1 d2 == EQ


{-| Get ordinal suffix for a day number.
-}
ordinalSuffix : Int -> String
ordinalSuffix n =
    let
        lastTwo =
            modBy 100 n

        lastOne =
            modBy 10 n
    in
    if lastTwo >= 11 && lastTwo <= 13 then
        "th"

    else
        case lastOne of
            1 -> "st"
            2 -> "nd"
            3 -> "rd"
            _ -> "th"


{-| Check if a year is a leap year using the Date library.
-}
isLeapYear : Int -> Bool
isLeapYear year =
    daysInMonth year Time.Feb == 29


{-| Calculate day of year using justinmimbs/date.
-}
dayOfYear : Date -> Int
dayOfYear date =
    Date.ordinalDay date


{-| Calculate days remaining in year.
-}
daysRemaining : Date -> Int
daysRemaining date =
    let
        year =
            Date.year date

        lastDay =
            Date.fromCalendarDate year Time.Dec 31
    in
    Date.diff Date.Days date lastDay


{-| Calculate ISO week number using justinmimbs/date.
-}
weekNumber : Date -> Int
weekNumber date =
    Date.weekNumber date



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
viewMonth model monthNum =
    div [ class "month-container" ]
        [ div [ class "month-header" ] [ text (monthName monthNum) ]
        , viewWeekdayHeader
        , viewMonthGrid model monthNum
        ]


viewWeekdayHeader : Html Msg
viewWeekdayHeader =
    div [ class "weekday-header" ]
        (List.map (\d -> div [ class "weekday" ] [ text (dayName d) ]) (List.range 0 6))


viewMonthGrid : Model -> Int -> Html Msg
viewMonthGrid model monthNum =
    let
        days =
            monthDays model.currentYear monthNum
    in
    div [ class "month-grid" ]
        (List.map (viewDay model monthNum) days)


viewDay : Model -> Int -> Maybe Int -> Html Msg
viewDay model monthNum maybeDay =
    case maybeDay of
        Nothing ->
            div [ class "day empty" ] []

        Just day ->
            let
                date =
                    Date.fromCalendarDate model.currentYear (intToMonth monthNum) day

                isToday =
                    case model.today of
                        Just t ->
                            isSameDate date t

                        Nothing ->
                            False

                isSelected =
                    case model.selectedDate of
                        Just s ->
                            isSameDate date s

                        Nothing ->
                            False

                dow =
                    weekdayToInt (Date.weekday date)

                isWeekend =
                    dow == 0 || dow == 6

                dayClass =
                    "day"
                        ++ (if isToday then " today" else "")
                        ++ (if isSelected then " selected" else "")
                        ++ (if isWeekend then " weekend" else "")
            in
            div
                [ class dayClass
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
                dow =
                    weekdayToInt (Date.weekday date)

                dayOfYearVal =
                    dayOfYear date

                daysRemainingVal =
                    daysRemaining date

                weekNum =
                    weekNumber date

                year =
                    Date.year date

                monthNum =
                    Date.monthNumber date

                day =
                    Date.day date
            in
            div [ class "detail-overlay", onClick CloseDetail ]
                [ div [ class "detail-card", onClick CloseDetail ]
                    [ div [ class "detail-header" ]
                        [ span [ class "detail-day-name" ] [ text (fullDayName dow) ]
                        , button [ class "close-button", onClick CloseDetail ] [ text "×" ]
                        ]
                    , div [ class "detail-date" ]
                        [ span [ class "detail-month" ] [ text (monthName monthNum) ]
                        , span [ class "detail-day-number" ]
                            [ text (String.fromInt day ++ ordinalSuffix day) ]
                        , span [ class "detail-year" ] [ text (String.fromInt year) ]
                        ]
                    , div [ class "detail-info" ]
                        [ div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Day of Year:" ]
                            , span [ class "info-value" ] [ text (String.fromInt dayOfYearVal) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Days Remaining:" ]
                            , span [ class "info-value" ] [ text (String.fromInt daysRemainingVal) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Week Number:" ]
                            , span [ class "info-value" ] [ text (String.fromInt weekNum) ]
                            ]
                        , div [ class "info-row" ]
                            [ span [ class "info-label" ] [ text "Leap Year:" ]
                            , span [ class "info-value" ]
                                [ text
                                    (if isLeapYear year then
                                        "Yes"

                                     else
                                        "No"
                                    )
                                ]
                            ]
                        ]
                    , div [ class "detail-footer" ]
                        [ text "Tap anywhere to close" ]
                    ]
                ]
