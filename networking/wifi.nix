{ ... }:
{
  # The server is wired, and since kernel 6.18 this card floods the PCIe port
  # with corrected errors (tens of thousands per second)
  boot.blacklistedKernelModules = [ "rtl8723be" ];
}
