#import <Foundation/Foundation.h>
#import <mach-o/dyld.h>
#import <mach/mach.h>
#include <string.h>

#define MODULE_NAME    "ShadowTrackerExtra"
#define OFFSET_PATCH_1 0x0ULL
#define PATCH_WORD_1   0x00000000U
#define OFFSET_PATCH_2 0x0ULL
#define PATCH_WORD_2   0x00000000U
#define OFFSET_PATCH_3 0x0ULL
#define PATCH_WORD_3   0x00000000U

static uintptr_t kp_slide(const char *name) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char *n = _dyld_get_image_name(i);
        if (n && strstr(n, name)) return (uintptr_t)_dyld_get_image_vmaddr_slide(i);
    }
    return 0;
}

static void kp_rw(void *addr, size_t len) {
    uintptr_t page = (uintptr_t)addr & ~(uintptr_t)(vm_page_size - 1);
    size_t span = ((uintptr_t)addr + len) - page;
    vm_protect(mach_task_self(), page, span, false,
               VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY);
}

static void kp_patch32(uintptr_t addr, uint32_t v) {
    kp_rw((void *)addr, 4);
    *(uint32_t *)addr = v;
}

__attribute__((constructor))
static void kp_init(void) {
    @autoreleasepool {
        uintptr_t base = kp_slide(MODULE_NAME);
        NSLog(@"[kingPort] base=0x%lx", (unsigned long)base);
        if (!base) return;
        if (OFFSET_PATCH_1) kp_patch32(base + OFFSET_PATCH_1, PATCH_WORD_1);
        if (OFFSET_PATCH_2) kp_patch32(base + OFFSET_PATCH_2, PATCH_WORD_2);
        if (OFFSET_PATCH_3) kp_patch32(base + OFFSET_PATCH_3, PATCH_WORD_3);
        NSLog(@"[kingPort] loaded");
    }
}
