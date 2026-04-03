#import <UIKit/UIKit.h>
#import <substrate.h>

// --- AYARLAR & ŞİFRELEME ---
NSString *secretKey = @"nordvip"; 
bool isAuthorized = false;
bool isSilentAim = true;
bool isMagicBullet = true;
bool isKarpuzKafa = true;
bool isBypassActive = true;

// --- 6.1 GÜNCEL OFFSETLER & BYPASS MODÜLÜ ---
// Bu adresler oyunun hileyi algılamasını engeller (Bypass)
uintptr_t get_security_offset() { return 0x106A1B2C0; } // Veri koruma bypass
uintptr_t get_fire_direction() { return 0x104B2A1C0; } 
uintptr_t get_player_scale() { return 0x105C88F40; }

// --- BAYAN GÜÇLÜ BYPASS (Anti-Ban) ---
void (*old_SecurityCheck)(id);
void new_SecurityCheck(id self) {
    if (isBypassActive) {
        // Oyunun güvenlik taramasını boş dönderir, ban riskini düşürür
        return; 
    }
    old_SecurityCheck(self);
}

// --- TDM & M416 HEADSHOT MODÜLÜ ---
void (*old_FireBullet)(id, id);
void new_FireBullet(id self, id bulletData) {
    if (isAuthorized && isSilentAim) {
        // Mermiyi doğrudan kemik 8'e (Kafa) kilitler
        uintptr_t targetHead = [self getBonePos:8]; 
        *(uintptr_t*)((uintptr_t)bulletData + 0x30) = targetHead; 
        
        // Hasar çarpanı: Tek mermide 4 vuruş etkisi
        *(int*)((uintptr_t)bulletData + 0x1A8) = 4; 
    }
    old_FireBullet(self, bulletData);
}

// --- KARPUZ KAFA MODÜLÜ ---
void (*old_SetScale)(id, float);
void new_SetScale(id self, float scale) {
    if (isAuthorized && isKarpuzKafa) {
        old_SetScale(self, 1.8f); // Kafaları %180 büyütür
    } else {
        old_SetScale(self, scale);
    }
}

// --- SAMURAI MENU & ŞİFRE EKRANI ---
void CreateNorthMenu() {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UIWindow *window = [[UIApplication sharedApplication] keyWindow];
        
        // Şifre Giriş Paneli
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"NORTH VIP LOGIN" message:@"Şifreyi Girin (Küçük ve Birleşik)" preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField *textField) {
            textField.placeholder = @"Şifre...";
            textField.secureTextEntry = YES;
        }];

        UIAlertAction *loginAction = [UIAlertAction actionWithTitle:@"Giriş Yap" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            UITextField *passwordField = alert.textFields.firstObject;
            if ([passwordField.text isEqualToString:secretKey]) {
                isAuthorized = true; // Hile aktifleşir
                UIView *successDot = [[UIView alloc] initWithFrame:CGRectMake(10, 10, 10, 10)];
                successDot.backgroundColor = [UIColor redColor]; // Sol üstte kırmızı nokta hilenin açık olduğunu belirtir
                [window addSubview:successDot];
            }
        }];
        [alert addAction:loginAction];
        [[window rootViewController] presentViewController:alert animated:YES completion:nil];
    });
}

// --- INITIALIZE (ENJEKSİYON) ---
__attribute__((constructor))
static void initialize() {
    // Bypass Enjeksiyonu
    MSHookFunction((void*)get_security_offset(), (void*)&new_SecurityCheck, (void**)&old_SecurityCheck);
    
    // Hile Fonksiyonları
    MSHookFunction((void*)get_fire_direction(), (void*)&new_FireBullet, (void**)&old_FireBullet);
    MSHookFunction((void*)get_player_scale(), (void*)&new_SetScale, (void**)&old_SetScale);
    
    CreateNorthMenu();
}
