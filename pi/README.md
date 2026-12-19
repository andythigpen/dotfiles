Install:
```
wget -O install.sh https://install.microsandbox.dev
bash install.sh
chmod 700 ~/.microsandbox
```

Setting up KVM:
```
sudo apt install cpu-checker
sudo kvm-ok
# KVM extensions not supported
sudo apt install qemu-kvm
# enabled SVM in BIOS
sudo kvm-ok
# now it is ok
```
