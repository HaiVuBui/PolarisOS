{ pkgs, ... }:
let
  # Beitong/Betop BTP-KP20D cycles XInput -> Switch (NS) -> BFM on Linux.
  # It locks into XInput only after receiving the two Microsoft OS descriptor
  # requests Windows sends within ~1.9 s of enumeration: the MS OS string
  # (index 0xEE) and the Extended Compat ID ("XUSB10", vendor request, wIndex 4).
  # xpad doesn't send them yet, so we do it from udev.
  # See https://github.com/blnahmt/beitong-linux-fix
  beitongXinput = pkgs.writers.writePython3 "beitong-xinput" {
    libraries = [ pkgs.python3Packages.pyusb ];
  } ''
    import sys
    import syslog
    import usb.core

    bus, addr = int(sys.argv[1]), int(sys.argv[2])
    dev = usb.core.find(bus=bus, address=addr)
    if dev is not None:
        try:
            s = dev.ctrl_transfer(0x80, 6, 0x03EE, 0, 255, timeout=500)
            if len(s) < 17:
                msg = "no MS OS descriptor"
            else:
                compat = dev.ctrl_transfer(0xC0, s[16], 0, 4, 40, timeout=500)
                msg = f"ok {bytes(compat[18:24])}"
        except usb.core.USBError as e:
            msg = f"failed: {e}"
        syslog.syslog(f"beitong-xinput {bus}-{addr}: {msg}")
  '';
in
{
  # Matches every 20bc mode (XInput and BFM); the Switch persona is 057e:*.
  # 20bc:5158 = wired pad, 20bc:5159 = 2.4G dongle with a linked pad
  # (the bare, unlinked dongle enumerates as 20dd:5159 and is not matched).
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ENV{DEVTYPE}=="usb_device", ATTR{idVendor}=="20bc", ATTR{idProduct}=="515[89]", RUN+="${beitongXinput} $attr{busnum} $attr{devnum}"

    # Raw HID access for the BEITONG iControl config tool (runs under Wine/Proton
    # with PROTON_ENABLE_HIDRAW). 2.4G dongle = 20dd:5159, wired pad = 20bc:5158.
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="20dd", ATTRS{idProduct}=="5159", MODE="0660", GROUP="input"
    KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="20bc", ATTRS{idProduct}=="5158", MODE="0660", GROUP="input"
  '';
}
