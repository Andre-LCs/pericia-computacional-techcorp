#include <stdio.h>
#include <string.h>

static const char *LAB_CASE = "TECHCORP-LAB";
static const char *SERVICE = "CorpSync_Service";
static const char *SERVER = "192.168.56.20";
static const char *URL = "http://192.168.56.20:8080/api/v1/sync";
static const char *TARGET = "C:\\Users\\analyst\\Documents\\Financeiro.xlsx";
static const char *USER = "analyst";
static const char *UA = "CorpSync-Lab/4.2.1";

int main(void) {
    char buffer[128];
    snprintf(buffer, sizeof(buffer), "%s -> %s", SERVICE, SERVER);
    printf("%s\n", buffer);
    printf("URL=%s\n", URL);
    printf("TARGET=%s\n", TARGET);
    printf("USER=%s\n", USER);
    printf("USER_AGENT=%s\n", UA);
    printf("CASE=%s\n", LAB_CASE);
    return 0;
}
