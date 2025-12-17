#!/usr/bin/env python3
import usb.core
import usb.util
from optfunc2 import *
import time
import os


class FastbootDevice:
    def __init__(self, vendor_id: int = 0x1f3a, product_id: int = 0x1010):
        """
        Initialize Fastboot device connection
        """
        self.device = usb.core.find(idVendor=vendor_id, idProduct=product_id)
        if self.device is None:
            raise ValueError("Device not found")
        
        self.ep_out = None
        self.ep_in = None
        self._configure_device()
    
    def _configure_device(self):
        """
        Configure USB device endpoints
        """
        #self.device.set_configuration()
        cfg = self.device.get_active_configuration()
        intf = cfg[(0, 0)]
        
        for ep in intf:
            if usb.util.endpoint_direction(ep.bEndpointAddress) == usb.util.ENDPOINT_OUT:
                self.ep_out = ep
            elif usb.util.endpoint_direction(ep.bEndpointAddress) == usb.util.ENDPOINT_IN:
                self.ep_in = ep
    
    def send_command(self, cmd: str) -> None:
        """
        Send command to the device
        """
        cmd_bytes = cmd.encode('utf-8') + b'\x00'
        self.ep_out.write(cmd_bytes)
    
    def read_response_str(self, cantimeout=True) -> str:
        """
        Read response from the device
        """
        if cantimeout:
            data = self.ep_in.read(self.ep_in.wMaxPacketSize)
        else:
            while True:
                try:
                    data = self.ep_in.read(self.ep_in.wMaxPacketSize)
                    break
                except usb.core.USBTimeoutError:
                    pass
            
        return bytes(data).decode('utf-8')
    
    def get_var(self, var_name: str = "all") -> str:
        """
        Send getvar command and return response
        """
        command = f"getvar:{var_name}" if var_name != "all" else "getvar:all"
        self.send_command(command)
        resp = self.read_response_str()
        
        if resp.startswith('OKAY'):
            return resp[4:]
        else:
            return resp


fb_device = FastbootDevice()

def _getvar(var_name: str = "all") -> None:
    """
    Get variable value
    """
    return fb_device.get_var(var_name)

@cmdline
def getvar(var_name: str) -> None:
    """
    Get variable value
    """
    print(f'{var_name}: {_getvar(var_name)}')

def download(binary_file: str) -> None:
    """
    Download binary file
    """
    boot_package = open(binary_file, "rb").read()
    fb_device.send_command(f'download:{len(boot_package):x}')
    print(fb_device.read_response_str())

    sum = 0
    # the slave device will receive the data by block of 512 bytes.
    # If we send too fast, some data will be lost.
    for i in range(0, len(boot_package), 0x200):
        fb_device.ep_out.write(boot_package[i:i+0x200])
        sum += len(boot_package[i:i+0x200])
        #time.sleep(0.0001) # the sleep maybe is necessary
    
    # Here the slave device should print "fastboot transfer finish" by serial.
    print(f'{sum:x} bytes sent')
    
    # the slave device will print "OKAY"
    fb_device.read_response_str(cantimeout=False)
    print('download done')
    

@cmdline
def burn_uboot(uboot = "../boot_package.fex") -> None:
    """
    burn uboot
    """
    #max_dl_sz = int(_getvar("max-download-size"), 16)
    
    download(uboot)
    
    #return
    print('flash uboot')
    fb_device.send_command("flash:u-boot")
    print(fb_device.read_response_str(cantimeout=False))
    
    print('reboot')
    reboot()
    print('reboot done')

@cmdline
def test() -> None:
    """
    test connection
    """
    print(fb_device.get_var("max-download-size"))

@cmdline
def reboot() -> None:
    """
    reboot
    """
    fb_device.send_command("reboot")
    print(fb_device.read_response_str())

@cmdline
def ck_atf() -> None:
    """
    check atf
    """
    fb_device.send_command("ckatf")
    print(fb_device.read_response_str())

def mydl_data_size(binary_file: str) -> None:
    """
    set download size
    """
    fb_device.send_command(f'mydl_data_size:{os.path.getsize(binary_file):x}')
    print(fb_device.read_response_str())

def mydl_addr(dl_addr: int) -> None:
    """
    set download address and ready to download binary data
    """
    fb_device.send_command(f'mydl_addr:{dl_addr:x}')
    print(fb_device.read_response_str())


def myboot(kernel_entry: int, r2: int) -> None:
    """
    boot kernel
    """
    fb_device.send_command(f'myboot:{kernel_entry:x}:{r2:x}')
    print(fb_device.read_response_str())

@cmdline
def kernel() -> None:
    """
    Download kernel image and dtb binary into specified address and boot it.
    """
    Image = "/home/ub22ss/aw-image-build/source/kernel/linux-5.4-h618/arch/arm64/boot/Image.gz"
    #Image = "/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618/vmlinuz-5.4.125"
    #Image = "/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618/myfb/kernel.bin"
    Image="/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618/u-boot.bin"
    dtb = "/home/ub22ss/aw-image-build/source/u-boot/v2018.07-h618/sunxi.fex"
    
    print(f'kernel: {Image}')
    print(f'dtb: {dtb}')

    image_addr = 0x41000000
    dtb_addr =   0x44000000

    # create temporary files to align the binary files with 0x200 Bytes
    Image_align = f'{Image}.align'
    with open(Image_align, "wb") as f:
        f.write(open(Image, "rb").read())
        f.write(b'\x00' * (0x200 - (len(open(Image, "rb").read()) % 0x200)))
    Image = Image_align
    
    dtb_align = f'{dtb}.align'
    with open(dtb_align, "wb") as f:
        f.write(open(dtb, "rb").read())
        f.write(b'\x00' * (0x200 - (len(open(dtb, "rb").read()) % 0x200)))
    dtb = dtb_align
    
    
    def mydl(binary_file: str) -> None:
        """
        download binary file into H618 memory by uboot USB driver.
        args:
            binary_file: binary file to download
        """
        boot_package = open(binary_file, "rb").read()
        sum = 0
        # the slave device will receive the data by block of 512 bytes.
        # If we send too fast, some data will be lost.
        for i in range(0, len(boot_package), 0x200):
            fb_device.ep_out.write(boot_package[i:i+0x200])
            sum += len(boot_package[i:i+0x200])
            #time.sleep(0.001) # the sleep maybe is necessary
    
        # Here the slave device should print "fastboot transfer finish" by serial.
        print(f'{sum:x} bytes sent')
    
        # the slave device will print "OKAY"
        fb_device.read_response_str(cantimeout=False)
        print('mydl done')

    begin_time = time.time()
    mydl_data_size(dtb)   # tell u-boot the size of the dtb
    mydl_addr(dtb_addr) # tell u-boot the address to store the dtb
    mydl(dtb)
    end_time = time.time()
    print(f'download time: {end_time - begin_time}')
    

    begin_time = time.time()
    mydl_data_size(Image) # tell u-boot the size of the image
    mydl_addr(image_addr) # tell u-boot the address to store the image
    mydl(Image)       # download the image
    end_time = time.time()
    print(f'download time: {end_time - begin_time}')
    
    
    myboot(image_addr, dtb_addr)


@cmdline
def myread(addr: str) -> None:
    """
    read value of specified address
    args:
        addr: address
    """
    fb_device.send_command(f"myread:{addr}")
    print(fb_device.read_response_str())

@cmdline_default
def getenv(env_name: str) -> None:
    """
    get env of uboot
    args:
        env_name: env name
    """
    fb_device.send_command(f"getenv:{env_name}")
    print(fb_device.read_response_str())

@cmdline
def cli(cmd: str) -> None:
    """
    used to run uboot command in uboot
    args:
        cmd: uboot command
    """
    fb_device.send_command(f"uboot-cli:{cmd}")
    fb_device.read_response_str(cantimeout=False)



if __name__ == "__main__":
    cmdline_start(globals=globals(), has_abbrev=True)