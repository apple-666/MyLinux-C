# Linux C · 从文件描述符到 TCP 回声服务

[![Linux C](https://github.com/apple-666/MyLinux-C/actions/workflows/build.yml/badge.svg)](https://github.com/apple-666/MyLinux-C/actions/workflows/build.yml) · **93 个 C 源文件** · Linux / GCC / POSIX

**Linux systems programming in C.** Build the examples on Ubuntu, observe how processes share resources, then run a TCP echo server on localhost. [Start with the build](#build) · [TCP lab](#tcp)

在终端里启动一个服务，发送 `apple come on`，收到 `APPLE COME ON`。从这个小实验出发，沿着文件描述符、进程、线程和套接字，弄清 Linux 如何传递数据。

## Build

在安装了 Git、GCC 和 Bash 的 Ubuntu 上执行。检查脚本将产物写进临时目录，结束后自动清理。

```bash
git clone https://github.com/apple-666/MyLinux-C.git
cd MyLinux-C
bash tools/check.sh
```

脚本检查 93 个源文件，组合链接多文件练习，并运行求和、四则运算和 fork 示例。观察 `sum(10)==[45]`，这里累加的是 0 到 9。编译通过不代表所有练习都可以直接运行，涉及文件写入、信号和守护进程的示例请先读源码，再到隔离的练习目录实验。

## 学习路线

```mermaid
flowchart LR
    A[编译与链接] --> B[文件描述符]
    B --> C[进程与管道]
    C --> D[信号与回收]
    C --> E[线程与同步]
    B --> F[TCP 与 UDP]
    D --> G[多客户端服务]
    F --> G
```

| 章节 | 动手实验 | 检查理解 |
| --- | --- | --- |
| [03 编译与链接](03_makefile/) | 修改 main 传给 sum 的参数 | 为什么不能只编译 main.c？ |
| [04 文件与目录](04_文件和目录/) | 对比 dup 和 dup2 | 两个描述符是否共享偏移量？ |
| [05 进程控制](05_进程控制/) | 运行 fork.c，记录父子 PID | 哪些输出顺序不固定？ |
| [06 进程间通信](06_进程间通信/) | 比较匿名管道、FIFO、mmap | 读端什么时候收到 EOF？ |
| [07 信号](07_信号/) | 阅读 sigaction 和 SIGCHLD 示例 | 父进程如何回收子进程？ |
| [08 线程](08_守护进程和线程/) | 比较 join 与 detach | 谁负责回收线程资源？ |
| [09 线程同步](09_线程同步/) | 对比互斥锁、条件变量和信号量 | 为什么醒来后需要重新检查条件？ |
| [10 网络编程](10_socket/) | TCP、UDP、多客户端、DNS 与 HTTP | 哪些操作会让后续连接等待？ |

## TCP

在仓库根目录打开两个终端。先在 A 启动服务端，再在 B 发起一次连接。请确保本机 8080 端口空闲。

**A · Server**
```bash
gcc 10_socket/Socket编程/TCP/1_tcp_socket_server.c -o /tmp/linux-c-server
/tmp/linux-c-server
```

**B · Client**
```bash
gcc 10_socket/Socket编程/TCP/0_tcp_socket_client.c -o /tmp/linux-c-client
/tmp/linux-c-client
```

客户端打印 `APPLE COME ON` 后双方退出。服务端用监听描述符接收连接，用 accept 返回的新描述符读写数据。单次 read 只能读取当前可用的一段字节，实际协议需要自己定义消息边界。

**继续实验**　打开 [顺序处理版](10_socket/Socket编程/TCP/一服务端对多客户端/) 和 [多进程版](10_socket/Socket编程/TCP/一服务端对多客户端（多进程版本）/)，找到 accept 和 fork 的位置。让一个客户端保持连接，再连接第二个，比较等待行为。最后对照 [UDP 示例](10_socket/Socket编程/UDP/)，找出数据报中对端地址的来源。

网络章节整理自 [MyLinuxSocket](https://github.com/apple-666/MyLinuxSocket/tree/e90dec1260628f084e1c9eec365b8b0844ab931c)，原仓库保留历史记录。本仓库以 UTF-8 保存整合后的网络示例。
