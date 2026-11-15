{ pkgs, ... }:
let
  # Beitong/Betop BTP-KP20D boots in DirectInput (HID) mode on Linux, which
  # gives a scrambled button/trigger layout. Windows flips it to XInput by
  # requesting the Microsoft OS string descriptor (index 0xEE); we do the same.
  # The pad then re-enumerates with an XInput interface handled by xpad.
  beitongXinput = pkgs.writers.writePython3 "beitong-xinput" {
    libraries = [ pkgs.python3Packages.pyusb ];
  } ''
    import sys
    import usb.core

    bus, addr = int(sys.argv[1]), int(sys.argv[2])
    dev = usb.core.find(bus=bus, address=addr)
    if dev is not None:
        try:
            dev.ctrl_transfer(0x80, 6, 0x03EE, 0, 255, timeout=1000)
        except usb.core.USBError:
            pass
  '';
in
{
  # Fires only while interface 0 is HID (DInput mode); in XInput mode it is
  # class ff, so the rule does not loop after the switch.
  # 5158 = wired, 5159 = 2.4G dongle.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_interface", ATTRS{idVendor}=="20bc", ATTRS{idProduct}=="515[89]", ATTR{bInterfaceNumber}=="00", ATTR{bInterfaceClass}=="03", RUN+="${beitongXinput} $attr{busnum} $attr{devnum}"
  '';
}
