{
  # The G502's onboard-profile flash commits time out and its stored profile
  # yields a bogus DPI, so run it in host mode (RAM only) and set DPI on every plug-in.
  flake.modules.nixos.hail = {pkgs, ...}: let
    g502HostMode = pkgs.writers.writePython3 "g502-host-mode" {} ''
      import os
      import select
      import sys

      DPI = 1600
      fd = os.open(sys.argv[1], os.O_RDWR)


      def req(feat, fn, *params):
          msg = bytes([0x10, 0xFF, feat, (fn << 4) | 0x0A, *params])
          os.write(fd, msg.ljust(7, b"\0"))
          while select.select([fd], [], [], 1.0)[0]:
              d = os.read(fd, 64)
              if d[2] == 0xFF:
                  sys.exit(f"HID++ error {d[5]:#x} on feature {feat:#x}")
              if d[2] == feat and d[3] == msg[3]:
                  return d
          sys.exit(f"timeout on feature {feat:#x}")


      def feature(fid):
          return req(0x00, 0, fid >> 8, fid & 0xFF)[4]


      req(feature(0x8100), 1, 0x02)  # setOnboardMode(host)
      req(feature(0x2201), 3, 0x00, DPI >> 8, DPI & 0xFF)  # setSensorDpi
    '';
  in {
    # Host mode sends DPI-down as mouse button 7 (no 0x1b04 to divert it), so drop it in the kernel.
    services.udev.extraHwdb = ''
      evdev:input:b0003v046DpC08B*
       KEYBOARD_KEY_90007=reserved
    '';
    services.udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="hidraw", ENV{ID_VENDOR_ID}=="046d", ENV{ID_MODEL_ID}=="c08b", ENV{ID_USB_INTERFACE_NUM}=="01", RUN+="${g502HostMode} $devnode"
    '';
  };
}
