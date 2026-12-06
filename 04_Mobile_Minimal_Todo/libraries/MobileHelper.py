"""Helper keywords for Minimal-Todo tests that are awkward to express in pure Robot syntax.

- Long-press drag (ItemTouchHelper needs a hold before moving, which `mobile: dragGesture` does not do)
- Tapping a value on the radial clock of the Material TimePicker
- Building the exact date/time strings the app renders, based on the *device* clock
"""
import calendar
import datetime
import math
import time

from robot.api import logger
from robot.libraries.BuiltIn import BuiltIn
from selenium.webdriver.common.actions import interaction
from selenium.webdriver.common.actions.action_builder import ActionBuilder
from selenium.webdriver.common.actions.pointer_input import PointerInput


class MobileHelper:
    ROBOT_LIBRARY_SCOPE = "GLOBAL"

    @property
    def _driver(self):
        return BuiltIn().get_library_instance("AppiumLibrary")._current_application()

    # ------------------------------------------------------------------ gestures
    def long_press_and_drag(self, start_x, start_y, end_x, end_y, hold_seconds=1.2, steps=10):
        """Presses and holds at the start point, then moves to the end point in small steps and releases."""
        sx, sy, ex, ey = int(start_x), int(start_y), int(end_x), int(end_y)
        finger = PointerInput(interaction.POINTER_TOUCH, "finger")
        actions = ActionBuilder(self._driver, mouse=finger)
        actions.pointer_action.move_to_location(sx, sy)
        actions.pointer_action.pointer_down()
        actions.pointer_action.pause(float(hold_seconds))
        for i in range(1, int(steps) + 1):
            actions.pointer_action.move_to_location(
                int(sx + (ex - sx) * i / int(steps)), int(sy + (ey - sy) * i / int(steps)))
            actions.pointer_action.pause(0.05)
        actions.pointer_action.pause(0.3)
        actions.pointer_action.release()
        actions.perform()

    def tap_time_dial(self, dial_locator_id, value, unit):
        """Selects `value` on the radial clock. `unit` is `hour` (1-12) or `minute` (0-59).

        12 o'clock is at the top; each hour is 30 degrees and each minute 6 degrees clockwise.
        The dial element also contains the AM/PM row below the clock, so the clock circle is the
        square at the top of the element (centre = top + width/2), not the centre of the element.
        Hours are tapped. Minutes are selected by a short drag that ends on the value, because a
        plain tap snaps to the nearest multiple of 5 (00, 05, 10, ...).
        """
        el = self._driver.find_element("id", dial_locator_id)
        r = el.rect
        cx, cy = r["x"] + r["width"] / 2, r["y"] + r["width"] / 2
        radius = r["width"] * 0.33
        value = int(value)

        def point(degrees):
            angle = math.radians(degrees)
            return int(cx + radius * math.sin(angle)), int(cy - radius * math.cos(angle))

        if unit == "hour":
            x, y = point((value % 12) * 30)
            self._driver.execute_script("mobile: clickGesture", {"x": x, "y": y})
            return
        self._drag_dial_to(point, value * 6)

    def _drag_dial_to(self, point, degrees):
        """Short clockwise drag along the dial that ends exactly at `degrees`."""
        finger = PointerInput(interaction.POINTER_TOUCH, "finger")
        actions = ActionBuilder(self._driver, mouse=finger)
        actions.pointer_action.move_to_location(*point(degrees - 12))
        actions.pointer_action.pointer_down()
        for step in range(1, 7):
            actions.pointer_action.move_to_location(*point(degrees - 12 + 2 * step))
            actions.pointer_action.pause(0.05)
        actions.pointer_action.pause(0.2)
        actions.pointer_action.release()
        actions.perform()

    def select_minute_on_time_dial(self, dial_locator_id, minutes_header_id, minute, attempts=8):
        """Drags the minute hand to `minute`, reads the header and corrects the angle by the
        difference until the header shows the expected minute. One minute is only 6 degrees, so a
        few pixels of error in the estimated dial centre can land one minute off; the read-back
        loop makes the selection exact without relying on pixel-perfect geometry."""
        minute = int(minute)
        el = self._driver.find_element("id", dial_locator_id)
        r = el.rect
        cx, cy = r["x"] + r["width"] / 2, r["y"] + r["width"] / 2
        radius = r["width"] * 0.33

        def point(degrees):
            angle = math.radians(degrees)
            return int(cx + radius * math.sin(angle)), int(cy - radius * math.cos(angle))

        degrees = minute * 6
        actual = None
        for attempt in range(1, int(attempts) + 1):
            self._drag_dial_to(point, degrees)
            time.sleep(0.3)
            actual = int(self._driver.find_element("id", minutes_header_id).text)
            logger.info(f"minute attempt {attempt}: dragged to {degrees:.1f} deg -> header shows {actual:02d}")
            if actual == minute:
                return
            diff = (minute - actual + 30) % 60 - 30   # shortest way round the dial, -30..29 minutes
            degrees += diff * 3                       # half-minute steps so the correction cannot overshoot
        raise AssertionError(f"Could not select minute {minute:02d} on the dial (header shows {actual:02d})")

    # ------------------------------------------------------------------ dates
    def get_device_datetime(self):
        """Returns the emulator/device local time as a Python datetime."""
        raw = self._driver.execute_script("mobile: getDeviceTime", {"format": "YYYY-MM-DD HH:mm:ss"})
        return datetime.datetime.strptime(raw, "%Y-%m-%d %H:%M:%S")

    def get_future_date(self, day, months_ahead=1):
        """Returns a datetime for `day` of the month that is `months_ahead` after the device's current month."""
        now = self.get_device_datetime()
        month_index = now.month - 1 + int(months_ahead)
        year, month = now.year + month_index // 12, month_index % 12 + 1
        day = min(int(day), calendar.monthrange(year, month)[1])
        return datetime.datetime(year, month, day)

    def get_yesterday(self):
        return self.get_device_datetime() - datetime.timedelta(days=1)

    def get_default_reminder_datetime(self):
        """The app's default reminder: device time + 1 hour, minutes set to 00."""
        return (self.get_device_datetime() + datetime.timedelta(hours=1)).replace(minute=0, second=0)

    def get_next_reminder_slot(self, lead_seconds=90):
        """Returns the first full minute (seconds = 00) that is at least `lead_seconds` after the device time.
        e.g. 10:00:20 + 90 s -> 10:02, 10:00:40 + 90 s -> 10:03 (the reminder can only be set to whole minutes,
        and the lead time leaves room for the ~20-30 s it takes to fill in the form)."""
        target = self.get_device_datetime() + datetime.timedelta(seconds=int(lead_seconds))
        if target.second or target.microsecond:
            target = target.replace(second=0, microsecond=0) + datetime.timedelta(minutes=1)
        return target

    def get_seconds_until(self, date, grace_seconds=0):
        """Seconds from now (device clock) until `date` + `grace_seconds`; at least 1."""
        remaining = (date - self.get_device_datetime()).total_seconds() + int(grace_seconds)
        return max(1, int(remaining))

    def get_time_parts(self, date):
        """Splits a datetime into 12-hour picker values as strings: ('4', '7', 'PM').
        Strings (not ints) because they are compared with the text shown in the picker header."""
        return str(date.hour % 12 or 12), str(date.minute), "PM" if date.hour >= 12 else "AM"

    def build_reminder_texts(self, date, hour=None, minute=None, ampm=None):
        """Builds the strings the app shows for a reminder (12-hour device format).

        Returns a dictionary with keys: picker_desc, date_field, time_field, summary, card.
        If hour/minute/ampm are given they override the time part of `date`.
        """
        if hour is not None:
            h12, m = int(hour), int(minute)
            h24 = (h12 % 12) + (12 if str(ampm).upper() == "PM" else 0)
            date = date.replace(hour=h24, minute=m)
        h12 = date.hour % 12 or 12
        time_text = f"{h12}:{date.minute:02d} {'PM' if date.hour >= 12 else 'AM'}"
        mon = date.strftime("%b")
        return {
            "picker_desc": f"{date.day:02d} {date.strftime('%B')} {date.year}",
            "date_field": f"{date.day} {mon}, {date.year}",
            "time_field": time_text,
            "summary": f"Reminder set for {date.day} {mon}, {date.year}, {time_text}",
            "card": f"{mon} {date.day}, {date.year}  {time_text}",
        }
