//
//  FUBeautyDefine.h
//  FUBeautyUIComponent
//
//  Created by 项林平 on 2022/6/9.
//

#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>

#ifndef FUBeautyDefine_h
#define FUBeautyDefine_h


#pragma mark - Const

extern const CGFloat FUBeautyCategoryViewHeight;

extern const CGFloat FUBeautyFunctionViewOverallHeight;

extern const CGFloat FUBeautyFunctionSliderHeight;

extern NSString * const FUPersistentBeautySkinKey;

extern NSString * const FUPersistentBeautySkinSegmentationKey;

extern NSString * const FUPersistentBeautyShapeKey;

extern NSString * const FUPersistentBeautyFilterKey;

extern NSString * const FUPersistentBeautySelectedFilterIndexKey;


#pragma mark - Enum

typedef NS_ENUM(NSInteger, FUBeautyCategory) {
    FUBeautyCategoryNone = -1,
    FUBeautyCategorySkin = 0,       //美肤
    FUBeautyCategoryShape = 1,      //美型
    FUBeautyCategoryFilter = 2      //滤镜
};

typedef NS_ENUM(NSUInteger, FUBeautySkin) {
    FUBeautySkinBlurLevel = 0,
    FUBeautySkinColorLevel,
    FUBeautySkinRedLevel,
    FUBeautySkinSharpen,
    FUBeautySkinFaceThreed,
    FUBeautySkinEyeBright,
    FUBeautySkinToothWhiten,
    FUBeautySkinRemovePouchStrength,
    FUBeautySkinRemoveNasolabialFoldsStrength,
    FUBeautySkinAntiAcneSpot,
    FUBeautySkinClarity,
    FUBeautySkinBodyBlurLevel,      // 全身磨皮，SDK key: body_blur_level，范围 0.0-6.0，仅 4 级机型
    FUBeautySkinFacialPlump         // 面部丰盈，SDK key: facial_plump，范围 0.0-1.0，高端机
};

typedef NS_ENUM(NSUInteger, FUBeautyShape) {
    FUBeautyShapeCheekThinning = 0,
    FUBeautyShapeCheekV,
    FUBeautyShapeCheekNarrow,
    FUBeautyShapeCheekShort,
    FUBeautyShapeCheekSmall,
    FUBeautyShapeCheekbones,
    FUBeautyShapeLowerJaw,
    FUBeautyShapeEyeEnlarging,
    FUBeautyShapeEyeCircle,
    FUBeautyShapeChin,
    FUBeautyShapeForehead,
    FUBeautyShapeNose,
    FUBeautyShapeMouth,
    FUBeautyShapeLipThick,
    FUBeautyShapeEyeHeight,
    FUBeautyShapeCanthus,
    FUBeautyShapeEyeLid,
    FUBeautyShapeEyeSpace,
    FUBeautyShapeEyeRotate,
    FUBeautyShapeLongNose,
    FUBeautyShapePhiltrum,
    FUBeautyShapeSmile,
    FUBeautyShapeBrowHeight,
    FUBeautyShapeBrowSpace,
    FUBeautyShapeBrowThick,
    FUBeautyShapeEyePupil,        // 瞳孔大小，SDK key: intensity_eye_pupil，范围 0.0-1.0，双向滑杆，全机型
    FUBeautyShapeCustomWarpFaceLift,   // 面部提拉，custom_warp_face_lift，0.0-1.0，默认 0.0
    FUBeautyShapeCustomWarpSmallHead,  // 小头，custom_warp_small_head，0.0-1.0，默认 0.0
    FUBeautyShapeCustomWarpEyeOutter,  // 外眼角，custom_warp_eye_outter，0.0-1.0，默认 0.5
    FUBeautyShapeCustomWarpMouthWidth, // 嘴巴宽度，custom_warp_mouth_width，0.0-1.0，默认 0.5
    FUBeautyShapeCustomWarpNoseAlar,   // 鼻翼，custom_warp_nose_alar，0.0-1.0，默认 0.5
    FUBeautyShapeCustomWarpNoseBridge,
    FUBeautyShapeCustomWarpNoseTip,
    FUBeautyShapeLipPout,
    FUBeautyShapeCheekLong,
    FUBeautyShapeCheekCircle,
    FUBeautyShapeCheekOval
};

#pragma mark - Inline methods

static inline BOOL FUBeautyShapeIsFaceThinning(FUBeautyShape type) {
    return type == FUBeautyShapeCheekThinning || type == FUBeautyShapeCheekLong ||
        type == FUBeautyShapeCheekCircle || type == FUBeautyShapeCheekOval;
}

static inline CGFloat FUBeautyHeightIncludeBottomSafeArea(CGFloat height) {
    if (@available(iOS 11.0, *)) {
        UIWindow *keyWindow = [UIApplication sharedApplication].delegate.window;
        if (!keyWindow) {
            keyWindow = [UIApplication sharedApplication].windows.firstObject;
        }
        height += keyWindow.safeAreaInsets.bottom;
    }
    return height;
}

static inline NSString * FUBeautyStringWithKey(NSString *key) {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"FUBeautyComponent" ofType:@"framework" inDirectory:@"Frameworks"];
    NSBundle *bundle = [NSBundle bundleWithPath:path];
    return [bundle localizedStringForKey:key value:nil table:@"FUBeautyComponent"];
}

static inline UIImage * FUBeautyImageNamed(NSString *name) {
    NSString *path = [[NSBundle mainBundle] pathForResource:@"FUBeautyComponent" ofType:@"framework" inDirectory:@"Frameworks"];
    NSBundle *bundle = [NSBundle bundleWithPath:path];
    return [UIImage imageNamed:name inBundle:bundle compatibleWithTraitCollection:nil];;
}

#endif /* FUBeautyDefine_h */
