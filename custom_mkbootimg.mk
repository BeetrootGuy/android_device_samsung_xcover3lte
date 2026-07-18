$(warning PRODUCT_OUT is [$(PRODUCT_OUT)])
LOCAL_PATH := $(call my-dir)


#-------------------------------------------#
# Generate uBoot from the kernel (Image.gz) #
#-------------------------------------------#
IMAGE_GZ := $(KERNEL_OUT)/arch/$(KERNEL_ARCH)/boot/Image.gz

$(INSTALLED_UBOOT_TARGET): $(MKIMAGE)
	$(MKIMAGE) $(BOARD_UBOOT_ARGS) -d $(IMAGE_GZ) $@
	@echo ----- Made uBoot -------- $@

#-------------------------------------------#
# Generate dt.img                           #
#-------------------------------------------#

$(INSTALLED_DTIMAGE_TARGET): $(TARGET_CUSTOM_DTBTOOL) $(INSTALLED_KERNEL_TARGET)
	$(call pretty,"Target dt image: $@")
	$(hide) $(TARGET_CUSTOM_DTBTOOL) $(BOARD_DTBTOOL_ARGS) -o $@ -p $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/scripts/dtc/ $(TARGET_OUT_INTERMEDIATES)/KERNEL_OBJ/arch/$(KERNEL_ARCH)/boot/dts/
	@echo -e ${CL_CYN}"Made DT image: $@"${CL_RST}

#-------------------------------------------#
#	      Generate Boot.img	  	    #
#-------------------------------------------#

TARGET_BOOT_ROOT_OUT := $(PRODUCT_OUT)/root
boot_uncompressed_ramdisk := $(PRODUCT_OUT)/ramdisk-boot.cpio
boot_ramdisk := $(PRODUCT_OUT)/ramdisk-boot.cpio.gz
boot_kernel := $(PRODUCT_OUT)/kernel

$(boot_uncompressed_ramdisk): $(MKBOOTFS) $(TARGET_BOOT_ROOT_OUT)
	$(MKBOOTFS) $(TARGET_BOOT_ROOT_OUT) > $@

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(MKBOOTFS) $(MINIGZIP) \
		$(boot_uncompressed_ramdisk) \
		$(boot_kernel) \
		$(INSTALLED_DTIMAGE_TARGET)
	$(call pretty,"Target boot image: $@")
	$(MKBOOTFS) $(TARGET_BOOT_ROOT_OUT) > $(boot_uncompressed_ramdisk)
	$(MINIGZIP) < $(boot_uncompressed_ramdisk) > $(boot_ramdisk)
	@echo -e ${CL_CYN}"----- Making boot image ------"${CL_RST}
	@echo -e "$(BOARD_CUSTOM_MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@"
	$(hide) $(BOARD_CUSTOM_MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@

	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)
	@echo -e ${CL_CYN}"Made boot image: $@"${CL_RST}

#-------------------------------------------#
#		 	Generate recovery.img		 	#
#-------------------------------------------#

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(MKBOOTFS) $(MINIGZIP) \
		$(recovery_uncompressed_ramdisk) \
		$(recovery_kernel)
	mv $(TARGET_RECOVERY_ROOT_OUT)/sbin/adbd $(TARGET_RECOVERY_ROOT_OUT)/sbin/adbe
	$(MKBOOTFS) $(TARGET_RECOVERY_ROOT_OUT) > $(recovery_uncompressed_ramdisk)
	$(MINIGZIP) < $(recovery_uncompressed_ramdisk) > $(recovery_ramdisk)
	@echo -e ${CL_CYN}"----- Making recovery image ------"${CL_RST}
	@echo -e "$(BOARD_CUSTOM_MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(BOARD_MKRECOVERYIMG_ARGS) --output $@"
	$(hide) $(BOARD_CUSTOM_MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(BOARD_MKRECOVERYIMG_ARGS) --output $@

	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
	@echo -e ${CL_CYN}"Made recovery image: $@"${CL_RST}

