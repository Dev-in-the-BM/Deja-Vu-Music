#import <UIKit/UIKit.h>

void GLShowAlert(UIViewController *presenter, NSString *title, NSString *message, NSString *buttonTitle);
void GLShowChoice(UIViewController *presenter, NSString *title, NSArray *buttonTitles,
                  NSInteger destructiveIndex, NSInteger cancelIndex, void (^completion)(NSInteger index));
void GLShowTextPrompt(UIViewController *presenter, NSString *title, NSString *placeholder,
                      NSString *initialText, void (^completion)(NSString *text));
