//
//  FUCommonUIComponent.h
//  FUCommonUIComponent
//
//  Created by 项林平 on 2022/6/17.
//

#import <Foundation/Foundation.h>
#import "FUSegmentBar.h"
#import "FUSegmentedControl.h"
#import "FUTipHUD.h"
#import "FUInsetsLabel.h"
#import "FUSlider.h"
#import "FUItemsView.h"
#import "FUItemCell.h"
#import "FUSquareButton.h"
#import "FUAlertManager.h"

static inline UIImage * FUCommonUIDisclosureImage(void) {
    if (@available(iOS 13.0, *)) {
        UIImageSymbolConfiguration *configuration = [UIImageSymbolConfiguration configurationWithPointSize:9 weight:UIImageSymbolWeightMedium];
        return [UIImage systemImageNamed:@"chevron.right" withConfiguration:configuration];
    }
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(6, 10), NO, 0);
    UIBezierPath *path = [UIBezierPath bezierPath];
    [path moveToPoint:CGPointMake(1, 1)];
    [path addLineToPoint:CGPointMake(5, 5)];
    [path addLineToPoint:CGPointMake(1, 9)];
    path.lineWidth = 1.5;
    path.lineCapStyle = kCGLineCapRound;
    path.lineJoinStyle = kCGLineJoinRound;
    [[UIColor whiteColor] setStroke];
    [path stroke];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [image imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
}


//! Project version number for FUCommonUIComponent.
FOUNDATION_EXPORT double FUCommonUIComponentVersionNumber;

//! Project version string for FUCommonUIComponent.
FOUNDATION_EXPORT const unsigned char FUCommonUIComponentVersionString[];

// In this header, you should import all the public headers of your framework using statements like #import <FUCommonUIComponent/PublicHeader.h>
