//stat函数测试: 获取文件大小, 文件属主和组
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>
#include <unistd.h>
#include <sys/stat.h>
#include <fcntl.h>

int main(int argc, char *argv[])
{
	//int stat(const char *pathname, struct stat *buf);
	struct stat st;
	lstat(argv[1], &st);
	printf("size:[%lld], uid:[%u], gid:[%u]\n", (long long)st.st_size, (unsigned)st.st_uid, (unsigned)st.st_gid);

	return 0;
}
