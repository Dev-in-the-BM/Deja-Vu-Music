#import "GLPrompt.h"
#import "GLTheme.h"
#import <objc/runtime.h>
#import <objc/message.h>

static char GLPromptDelegateKey;

static id GLCreateAlertController(NSString *title, NSString *message, NSInteger style) {
    Class alertClass = NSClassFromString(@"UIAlertController");
    id (*send)(id, SEL, id, id, NSInteger) = (void *)objc_msgSend;
    return send(alertClass, @selector(alertControllerWithTitle:message:preferredStyle:), title, message, style);
}

static id GLCreateAlertAction(NSString *title, NSInteger style, void (^handler)(id)) {
    Class actionClass = NSClassFromString(@"UIAlertAction");
    id (*send)(id, SEL, id, NSInteger, id) = (void *)objc_msgSend;
    return send(actionClass, @selector(actionWithTitle:style:handler:), title, style, [handler copy]);
}

@interface GLLegacyPromptDelegate : NSObject <UIAlertViewDelegate, UIActionSheetDelegate>
@property (nonatomic, copy) void (^completion)(NSInteger index, NSString *text);
@property (nonatomic) NSInteger cancelIndex;
@property (nonatomic) BOOL hasTextField;
@end

@implementation GLLegacyPromptDelegate
- (void)alertView:(UIAlertView *)alert clickedButtonAtIndex:(NSInteger)buttonIndex {
    NSString *text = self.hasTextField ? [alert textFieldAtIndex:0].text : nil;
    if (self.completion) self.completion(buttonIndex == alert.cancelButtonIndex ? -1 : buttonIndex, text);
    objc_setAssociatedObject(alert, &GLPromptDelegateKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (void)actionSheet:(UIActionSheet *)sheet clickedButtonAtIndex:(NSInteger)buttonIndex {
    if (self.completion) self.completion(buttonIndex == self.cancelIndex ? -1 : buttonIndex, nil);
    objc_setAssociatedObject(sheet, &GLPromptDelegateKey, nil, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
@end

static GLLegacyPromptDelegate *GLKeepDelegate(id prompt, void (^completion)(NSInteger, NSString *)) {
    GLLegacyPromptDelegate *delegate = [GLLegacyPromptDelegate new];
    delegate.completion = completion;
    objc_setAssociatedObject(prompt, &GLPromptDelegateKey, delegate, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    return delegate;
}

void GLShowAlert(UIViewController *presenter, NSString *title, NSString *message, NSString *buttonTitle) {
    if (GLSupportsUIAlertController()) {
        id alert = GLCreateAlertController(title, message, UIAlertControllerStyleAlert);
        [alert addAction:GLCreateAlertAction(buttonTitle, UIAlertActionStyleDefault, nil)];
        [presenter presentViewController:alert animated:YES completion:nil];
    } else {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:title message:message delegate:nil
                                            cancelButtonTitle:buttonTitle otherButtonTitles:nil];
        [alert show];
    }
}

void GLShowChoice(UIViewController *presenter, NSString *title, NSArray *buttonTitles,
                  NSInteger destructiveIndex, NSInteger cancelIndex, void (^completion)(NSInteger)) {
    if (GLSupportsUIAlertController()) {
        id alert = GLCreateAlertController(title, nil, UIAlertControllerStyleActionSheet);
        [buttonTitles enumerateObjectsUsingBlock:^(NSString *buttonTitle, NSUInteger index, BOOL *stop) {
            UIAlertActionStyle style = index == (NSUInteger)cancelIndex ? UIAlertActionStyleCancel :
                (index == (NSUInteger)destructiveIndex ? UIAlertActionStyleDestructive : UIAlertActionStyleDefault);
            [alert addAction:GLCreateAlertAction(buttonTitle, style, ^(id action) {
                if (completion) completion(index == (NSUInteger)cancelIndex ? -1 : (NSInteger)index);
            })];
        }];
        [presenter presentViewController:alert animated:YES completion:nil];
    } else {
        UIActionSheet *sheet = [[UIActionSheet alloc] initWithTitle:title delegate:nil cancelButtonTitle:nil
                                               destructiveButtonTitle:nil otherButtonTitles:nil];
        GLLegacyPromptDelegate *delegate = GLKeepDelegate(sheet, ^(NSInteger index, NSString *text) {
            if (completion) completion(index);
        });
        sheet.delegate = delegate;
        for (NSString *buttonTitle in buttonTitles) [sheet addButtonWithTitle:buttonTitle];
        sheet.destructiveButtonIndex = destructiveIndex;
        sheet.cancelButtonIndex = cancelIndex;
        delegate.cancelIndex = cancelIndex;
        [sheet showInView:presenter.view];
    }
}

void GLShowTextPrompt(UIViewController *presenter, NSString *title, NSString *placeholder,
                      NSString *initialText, void (^completion)(NSString *text)) {
    if (GLSupportsUIAlertController()) {
        id alert = GLCreateAlertController(title, nil, UIAlertControllerStyleAlert);
        __weak id weakAlert = alert;
        [alert addTextFieldWithConfigurationHandler:^(UITextField *field) {
            field.placeholder = placeholder;
            field.text = initialText;
            field.autocapitalizationType = UITextAutocapitalizationTypeWords;
            field.keyboardAppearance = GLUsesDarkAppearance() ? UIKeyboardAppearanceDark : UIKeyboardAppearanceDefault;
        }];
        [alert addAction:GLCreateAlertAction(@"Cancel", UIAlertActionStyleCancel, nil)];
        [alert addAction:GLCreateAlertAction(@"Save", UIAlertActionStyleDefault, ^(id action) {
            id field = [[weakAlert textFields] objectAtIndex:0];
            NSString *text = [[[field text] stringByTrimmingCharactersInSet:
                               [NSCharacterSet whitespaceAndNewlineCharacterSet]] copy];
            if (text.length && completion) completion(text);
        })];
        [presenter presentViewController:alert animated:YES completion:nil];
    } else {
        UIAlertView *alert = [[UIAlertView alloc] initWithTitle:title message:nil delegate:nil cancelButtonTitle:@"Cancel"
                                             otherButtonTitles:@"Save", nil];
        GLLegacyPromptDelegate *delegate = GLKeepDelegate(alert, ^(NSInteger index, NSString *text) {
            NSString *name = [text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
            if (index >= 0 && name.length && completion) completion(name);
        });
        delegate.hasTextField = YES;
        alert.delegate = delegate;
        alert.alertViewStyle = UIAlertViewStylePlainTextInput;
        UITextField *field = [alert textFieldAtIndex:0];
        field.placeholder = placeholder;
        field.text = initialText;
        field.autocapitalizationType = UITextAutocapitalizationTypeWords;
        [alert show];
    }
}
