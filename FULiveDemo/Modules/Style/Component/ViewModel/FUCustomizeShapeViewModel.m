//
//  FUCustomizeShapeViewModel.m
//  FULiveDemo
//
//  Created by 项林平 on 2022/11/7.
//

#import "FUCustomizeShapeViewModel.h"
#import "FUStyleModel.h"

@interface FUCustomizeShapeViewModel ()

@property (nonatomic, assign) FUDevicePerformanceLevel performanceLevel;
@property (nonatomic, assign) NSInteger selectedFaceThinningIndex;

@end

@implementation FUCustomizeShapeViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.performanceLevel = [FURenderKit devicePerformanceLevel];
        self.selectedFaceThinningIndex = -1;
        self.selectedIndex = -1;
    }
    return self;
}

#pragma mark - Instance methods

- (void)setShapes:(NSArray<FUStyleShapeModel *> *)shapes {
    _shapes = [shapes copy];
    self.selectedFaceThinningIndex = -1;
    [shapes enumerateObjectsUsingBlock:^(FUStyleShapeModel *shape, NSUInteger index, BOOL *stop) {
        if (FUStyleShapeIsFaceThinning(shape.type)) {
            if (self.selectedFaceThinningIndex < 0 || shape.currentValue != 0) {
                self.selectedFaceThinningIndex = index;
            }
        }
    }];
    self.selectedIndex = -1;
}

- (void)setSelectedIndex:(NSInteger)selectedIndex {
    _selectedIndex = selectedIndex;
    if (selectedIndex >= 0 && selectedIndex < self.shapes.count &&
        FUStyleShapeIsFaceThinning(self.shapes[selectedIndex].type)) {
        self.selectedFaceThinningIndex = selectedIndex;
    }
}

- (void)setShapeValue:(double)value {
    if (self.selectedIndex < 0 || self.selectedIndex >= self.shapes.count) {
        return;
    }
    FUStyleShapeModel *model = self.shapes[self.selectedIndex];
    if (self.isEffectDisabled || model.performanceLevel > self.performanceLevel) {
        return;
    }
    if (FUStyleShapeIsFaceThinning(model.type)) {
        for (FUStyleShapeModel *shape in self.shapes) {
            if (shape != model && FUStyleShapeIsFaceThinning(shape.type)) {
                shape.currentValue = 0;
                [self setValue:0 forType:shape.type];
            }
        }
    }
    model.currentValue = value;
    [self setValue:model.currentValue forType:model.type];
}

- (NSString *)nameAtIndex:(NSUInteger)index {
    return self.shapes[index].name;
}

- (double)defaultValueAtIndex:(NSUInteger)index {
    return self.shapes[index].defaultValue;
}

- (double)currentValueAtIndex:(NSUInteger)index {
    return self.shapes[index].currentValue;
}


- (BOOL)isDefaultValueInMiddleAtIndex:(NSUInteger)index {
    return self.shapes[index].defaultValueInMiddle;
}

- (FUDevicePerformanceLevel)devicePerformanceLevelAtIndex:(NSUInteger)index {
    return self.shapes[index].performanceLevel;
}

#pragma mark - Private methods

- (void)setValue:(double)value forType:(FUStyleCustomizingShapeType)type {
    if (type == FUStyleCustomizingShapeTypeLipPout && self.performanceLevel < FUDevicePerformanceLevelVeryHigh) {
        value = 0;
    }
    switch (type) {
        case FUStyleCustomizingShapeTypeCheekThinning:
            [FURenderKit shareRenderKit].beauty.cheekThinning = value;
            break;
        case FUStyleCustomizingShapeTypeCheekV:
            [FURenderKit shareRenderKit].beauty.cheekV = value;
            break;
        case FUStyleCustomizingShapeTypeCheekNarrow:
            [FURenderKit shareRenderKit].beauty.cheekNarrow = value;
            break;
        case FUStyleCustomizingShapeTypeCheekShort:
            [FURenderKit shareRenderKit].beauty.cheekShort = value;
            break;
        case FUStyleCustomizingShapeTypeCheekSmall:
            [FURenderKit shareRenderKit].beauty.cheekSmall = value;
            break;
        case FUStyleCustomizingShapeTypeCheekbones:
            [FURenderKit shareRenderKit].beauty.intensityCheekbones = value;
            break;
        case FUStyleCustomizingShapeTypeLowerJaw:
            [FURenderKit shareRenderKit].beauty.intensityLowerJaw = value;
            break;
        case FUStyleCustomizingShapeTypeEyeEnlarging:
            [FURenderKit shareRenderKit].beauty.eyeEnlarging = value;
            break;
        case FUStyleCustomizingShapeTypeEyeCircle:
            [FURenderKit shareRenderKit].beauty.intensityEyeCircle = value;
            break;
        case FUStyleCustomizingShapeTypeChin:
            [FURenderKit shareRenderKit].beauty.intensityChin = value;
            break;
        case FUStyleCustomizingShapeTypeForehead:
            [FURenderKit shareRenderKit].beauty.intensityForehead = value;
            break;
        case FUStyleCustomizingShapeTypeNose:
            [FURenderKit shareRenderKit].beauty.intensityNose = value;
            break;
        case FUStyleCustomizingShapeTypeMouth:
            [FURenderKit shareRenderKit].beauty.intensityMouth = value;
            break;
        case FUStyleCustomizingShapeTypeLipThick:
            [FURenderKit shareRenderKit].beauty.intensityLipThick = value;
            break;
        case FUStyleCustomizingShapeTypeEyeHeight:
            [FURenderKit shareRenderKit].beauty.intensityEyeHeight = value;
            break;
        case FUStyleCustomizingShapeTypeCanthus:
            [FURenderKit shareRenderKit].beauty.intensityCanthus = value;
            break;
        case FUStyleCustomizingShapeTypeEyeLid:
            [FURenderKit shareRenderKit].beauty.intensityEyeLid = value;
            break;
        case FUStyleCustomizingShapeTypeEyeSpace:
            [FURenderKit shareRenderKit].beauty.intensityEyeSpace = value;
            break;
        case FUStyleCustomizingShapeTypeEyeRotate:
            [FURenderKit shareRenderKit].beauty.intensityEyeRotate = value;
            break;
        case FUStyleCustomizingShapeTypeLongNose:
            [FURenderKit shareRenderKit].beauty.intensityLongNose = value;
            break;
        case FUStyleCustomizingShapeTypePhiltrum:
            [FURenderKit shareRenderKit].beauty.intensityPhiltrum = value;
            break;
        case FUStyleCustomizingShapeTypeSmile:
            [FURenderKit shareRenderKit].beauty.intensitySmile = value;
            break;
        case FUStyleCustomizingShapeTypeBrowHeight:
            [FURenderKit shareRenderKit].beauty.intensityBrowHeight = value;
            break;
        case FUStyleCustomizingShapeTypeBrowSpace:
            [FURenderKit shareRenderKit].beauty.intensityBrowSpace = value;
            break;
        case FUStyleCustomizingShapeTypeBrowThick:
            [FURenderKit shareRenderKit].beauty.intensityBrowThick = value;
            break;
        case FUStyleCustomizingShapeTypeEyePupil:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"intensity_eye_pupil" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpFaceLift:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_face_lift" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpSmallHead:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_small_head" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpEyeOutter:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_eye_outter" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpMouthWidth:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_mouth_width" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpNoseAlar:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_alar" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpNoseBridge:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_bridge" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCustomWarpNoseTip:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_tip" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeLipPout:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"intensity_lip_pout" paramType:FUParamTypeDouble];
            break;
        case FUStyleCustomizingShapeTypeCheekLong:
            [FURenderKit shareRenderKit].beauty.cheekLong = value;
            break;
        case FUStyleCustomizingShapeTypeCheekCircle:
            [FURenderKit shareRenderKit].beauty.cheekCircle = value;
            break;
        case FUStyleCustomizingShapeTypeCheekOval:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"cheek_oval" paramType:FUParamTypeDouble];
            break;
    }
}

#pragma mark - Setters

- (void)setEffectDisabled:(BOOL)effectDisabled {
    if (_effectDisabled == effectDisabled) {
        return;
    }
    _effectDisabled = effectDisabled;
    if (effectDisabled) {
        for (FUStyleShapeModel *model in self.shapes) {
            [self setValue:model.defaultValueInMiddle ? 0.5 : 0 forType:model.type];
        }
    } else {
        for (FUStyleShapeModel *model in self.shapes) {
            [self setValue:model.currentValue forType:model.type];
        }
    }
}

@end
