-- A session that renders on the CPU (llvmpipe or softpipe) or runs inside a VM
-- gets lighter defaults: no animations, blur or shadows, and software cursors
-- so the pointer stays visible in VirtualBox / QEMU / KVM without affecting
-- real bare-metal hardware performance.
local paths = require("default.hypr.paths")
local is_vm = o.shell_succeeds(o.shell_quote(paths.omarchy_path .. "/bin/omarchy-hw-vm"))

if o.software_rendering_defaults() or is_vm then
  require("default.hypr.toggles.no-animations")
  hl.config({
    cursor = {
      no_hardware_cursors = true,
    },
  })
end
