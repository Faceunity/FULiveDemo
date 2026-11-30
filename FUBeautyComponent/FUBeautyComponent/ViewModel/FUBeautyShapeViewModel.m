//
//  FUBeautyShapeViewModel.m
//  FUBeautyComponent
//
//  Created by 项林平 on 2022/7/27.
//

#import "FUBeautyShapeViewModel.h"
#import "FUBeautyDefine.h"

#import <FURenderKit/FURenderKit.h>

@interface FUBeautyShapeViewModel ()

@property (nonatomic, copy) NSArray<FUBeautyShapeModel *> *beautyShapes;
@property (nonatomic, assign) NSInteger selectedFaceThinningIndex;

@end

@implementation FUBeautyShapeViewModel

#pragma mark - Initializer

- (instancetype)init {
    self = [super init];
    if (self) {
        self.performanceLevel = [FURenderKit devicePerformanceLevel];
        NSArray<FUBeautyShapeModel *> *defaultShapes = [self defaultShapes];
        if ([[NSUserDefaults standardUserDefaults] objectForKey:FUPersistentBeautyShapeKey]) {
            NSArray<FUBeautyShapeModel *> *localShapes = [self localShapes];
            self.beautyShapes = [self mergedShapesWithLocal:localShapes defaultShapes:defaultShapes];
            BOOL valuesChanged = [self normalizeShapeValues];
            if (valuesChanged || [self shapes:self.beautyShapes needMigrationFromLocal:localShapes defaultShapes:defaultShapes]) {
                [self saveShapesPersistently];
            }
        } else {
            self.beautyShapes = defaultShapes;
        }
        self.selectedFaceThinningIndex = -1;
        [self.beautyShapes enumerateObjectsUsingBlock:^(FUBeautyShapeModel *shape, NSUInteger index, BOOL *stop) {
            if (FUBeautyShapeIsFaceThinning(shape.type)) {
                if (self.selectedFaceThinningIndex < 0 || shape.currentValue != 0) {
                    self.selectedFaceThinningIndex = index;
                }
            }
        }];
        self.selectedIndex = -1;
    }
    return self;
}

#pragma mark - Instance methods

- (void)setSelectedIndex:(NSInteger)selectedIndex {
    _selectedIndex = selectedIndex;
    if (selectedIndex >= 0 && selectedIndex < self.beautyShapes.count &&
        FUBeautyShapeIsFaceThinning(self.beautyShapes[selectedIndex].type)) {
        self.selectedFaceThinningIndex = selectedIndex;
    }
}

- (void)saveShapesPersistently {
    if (self.beautyShapes.count == 0) {
        return;
    }
    NSMutableArray *shapes = [[NSMutableArray alloc] init];
    for (FUBeautyShapeModel *model in self.beautyShapes) {
        NSDictionary *dictionary = [model dictionaryWithValuesForKeys:@[@"name", @"type", @"currentValue", @"defaultValue", @"defaultValueInMiddle", @"performanceLevel"]];
        [shapes addObject:dictionary];
    }
    [[NSUserDefaults standardUserDefaults] setObject:shapes forKey:FUPersistentBeautyShapeKey];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)setShapeValue:(double)value {
    if (self.selectedIndex < 0 || self.selectedIndex >= self.beautyShapes.count) {
        return;
    }
    FUBeautyShapeModel *model = self.beautyShapes[self.selectedIndex];
    if (model.performanceLevel > self.performanceLevel) {
        return;
    }
    if (FUBeautyShapeIsFaceThinning(model.type)) {
        for (FUBeautyShapeModel *shape in self.beautyShapes) {
            if (shape != model && FUBeautyShapeIsFaceThinning(shape.type)) {
                shape.currentValue = 0;
                [self setValue:0 forType:shape.type];
            }
        }
    }
    model.currentValue = value;
    [self setValue:model.currentValue forType:model.type];
}

- (void)setAllShapeValues {
    for (FUBeautyShapeModel *shape in self.beautyShapes) {
        [self setValue:shape.currentValue forType:shape.type];
    }
}

- (void)recoverAllShapeValuesToDefault {
    for (FUBeautyShapeModel *shape in self.beautyShapes) {
        shape.currentValue = shape.defaultValue;
        [self setValue:shape.currentValue forType:shape.type];
    }
}

#pragma mark - Private methods

- (void)setValue:(double)value forType:(FUBeautyShape)type {
    if (type == FUBeautyShapeLipPout && self.performanceLevel < FUDevicePerformanceLevelVeryHigh) {
        value = 0;
    }
    switch (type) {
        case FUBeautyShapeCheekThinning:
            [FURenderKit shareRenderKit].beauty.cheekThinning = value;
            break;
        case FUBeautyShapeCheekV:
            [FURenderKit shareRenderKit].beauty.cheekV = value;
            break;
        case FUBeautyShapeCheekNarrow:
            [FURenderKit shareRenderKit].beauty.cheekNarrow = value;
            break;
        case FUBeautyShapeCheekShort:
            [FURenderKit shareRenderKit].beauty.cheekShort = value;
            break;
        case FUBeautyShapeCheekSmall:
            [FURenderKit shareRenderKit].beauty.cheekSmall = value;
            break;
        case FUBeautyShapeCheekbones:
            [FURenderKit shareRenderKit].beauty.intensityCheekbones = value;
            break;
        case FUBeautyShapeLowerJaw:
            [FURenderKit shareRenderKit].beauty.intensityLowerJaw = value;
            break;
        case FUBeautyShapeEyeEnlarging:
            [FURenderKit shareRenderKit].beauty.eyeEnlarging = value;
            break;
        case FUBeautyShapeEyeCircle:
            [FURenderKit shareRenderKit].beauty.intensityEyeCircle = value;
            break;
        case FUBeautyShapeChin:
            [FURenderKit shareRenderKit].beauty.intensityChin = value;
            break;
        case FUBeautyShapeForehead:
            [FURenderKit shareRenderKit].beauty.intensityForehead = value;
            break;
        case FUBeautyShapeNose:
            [FURenderKit shareRenderKit].beauty.intensityNose = value;
            break;
        case FUBeautyShapeMouth:
            [FURenderKit shareRenderKit].beauty.intensityMouth = value;
            break;
        case FUBeautyShapeLipThick:
            [FURenderKit shareRenderKit].beauty.intensityLipThick = value;
            break;
        case FUBeautyShapeEyeHeight:
            [FURenderKit shareRenderKit].beauty.intensityEyeHeight = value;
            break;
        case FUBeautyShapeCanthus:
            [FURenderKit shareRenderKit].beauty.intensityCanthus = value;
            break;
        case FUBeautyShapeEyeLid:
            [FURenderKit shareRenderKit].beauty.intensityEyeLid = value;
            break;
        case FUBeautyShapeEyeSpace:
            [FURenderKit shareRenderKit].beauty.intensityEyeSpace = value;
            break;
        case FUBeautyShapeEyeRotate:
            [FURenderKit shareRenderKit].beauty.intensityEyeRotate = value;
            break;
        case FUBeautyShapeLongNose:
            [FURenderKit shareRenderKit].beauty.intensityLongNose = value;
            break;
        case FUBeautyShapePhiltrum:
            [FURenderKit shareRenderKit].beauty.intensityPhiltrum = value;
            break;
        case FUBeautyShapeSmile:
            [FURenderKit shareRenderKit].beauty.intensitySmile = value;
            break;
        case FUBeautyShapeBrowHeight:
            [FURenderKit shareRenderKit].beauty.intensityBrowHeight = value;
            break;
        case FUBeautyShapeBrowSpace:
            [FURenderKit shareRenderKit].beauty.intensityBrowSpace = value;
            break;
        case FUBeautyShapeBrowThick:
            [FURenderKit shareRenderKit].beauty.intensityBrowThick = value;
            break;
        case FUBeautyShapeEyePupil:
            // intensity_eye_pupil: 0.0-1.0，0.5 为默认
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"intensity_eye_pupil" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpFaceLift:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_face_lift" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpSmallHead:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_small_head" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpEyeOutter:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_eye_outter" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpMouthWidth:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_mouth_width" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpNoseAlar:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_alar" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpNoseBridge:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_bridge" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCustomWarpNoseTip:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"custom_warp_nose_tip" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeLipPout:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"intensity_lip_pout" paramType:FUParamTypeDouble];
            break;
        case FUBeautyShapeCheekLong:
            [FURenderKit shareRenderKit].beauty.cheekLong = value;
            break;
        case FUBeautyShapeCheekCircle:
            [FURenderKit shareRenderKit].beauty.cheekCircle = value;
            break;
        case FUBeautyShapeCheekOval:
            [[FURenderKit shareRenderKit].beauty setParam:@(value) forName:@"cheek_oval" paramType:FUParamTypeDouble];
            break;
    }
}

- (NSArray<FUBeautyShapeModel *> *)mergedShapesWithLocal:(NSArray<FUBeautyShapeModel *> *)localShapes defaultShapes:(NSArray<FUBeautyShapeModel *> *)defaultShapes {
    NSMutableDictionary<NSNumber *, FUBeautyShapeModel *> *localShapesByType = [NSMutableDictionary dictionary];
    for (FUBeautyShapeModel *shape in localShapes) {
        localShapesByType[@(shape.type)] = shape;
    }
    NSMutableArray<FUBeautyShapeModel *> *mergedShapes = [NSMutableArray arrayWithCapacity:defaultShapes.count];
    for (FUBeautyShapeModel *defaultShape in defaultShapes) {
        FUBeautyShapeModel *localShape = localShapesByType[@(defaultShape.type)];
        if (localShape) {
            FUBeautyShapeModel *mergedShape = [[FUBeautyShapeModel alloc] init];
            mergedShape.name = defaultShape.name;
            mergedShape.type = defaultShape.type;
            mergedShape.defaultValue = defaultShape.defaultValue;
            mergedShape.defaultValueInMiddle = defaultShape.defaultValueInMiddle;
            mergedShape.performanceLevel = defaultShape.performanceLevel;
            mergedShape.currentValue = localShape.currentValue;
            [mergedShapes addObject:mergedShape];
        } else {
            [mergedShapes addObject:defaultShape];
        }
    }
    return [mergedShapes copy];
}

- (BOOL)shapes:(NSArray<FUBeautyShapeModel *> *)shapes needMigrationFromLocal:(NSArray<FUBeautyShapeModel *> *)localShapes defaultShapes:(NSArray<FUBeautyShapeModel *> *)defaultShapes {
    if (shapes.count != defaultShapes.count || localShapes.count != defaultShapes.count) {
        return YES;
    }
    for (NSUInteger index = 0; index < defaultShapes.count; index++) {
        if (localShapes[index].type != defaultShapes[index].type ||
            ![localShapes[index].name isEqualToString:defaultShapes[index].name] ||
            localShapes[index].performanceLevel != defaultShapes[index].performanceLevel) {
            return YES;
        }
    }
    return NO;
}

- (BOOL)normalizeShapeValues {
    BOOL hasActiveFace = NO;
    BOOL changed = NO;
    for (FUBeautyShapeModel *shape in self.beautyShapes) {
        BOOL shouldReset = shape.type == FUBeautyShapeLipPout && self.performanceLevel < FUDevicePerformanceLevelVeryHigh;
        if (FUBeautyShapeIsFaceThinning(shape.type) && shape.currentValue != 0) {
            shouldReset = hasActiveFace;
            hasActiveFace = YES;
        }
        if (shouldReset && shape.currentValue != 0) {
            shape.currentValue = 0;
            changed = YES;
        }
    }
    return changed;
}

- (NSArray<FUBeautyShapeModel *> *)localShapes {
    NSArray *shapes = [[NSUserDefaults standardUserDefaults] objectForKey:FUPersistentBeautyShapeKey];
    NSMutableArray *mutableShapes = [[NSMutableArray alloc] init];
    for (NSDictionary *shape in shapes) {
        FUBeautyShapeModel *model = [[FUBeautyShapeModel alloc] init];
        [model setValuesForKeysWithDictionary:shape];
        [mutableShapes addObject:model];
    }
    return [mutableShapes copy];
}

- (NSArray<FUBeautyShapeModel *> *)defaultShapes {
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    NSString *shapePath = self.performanceLevel == FUDevicePerformanceLevelLow_1 ? [bundle pathForResource:@"beauty_shape_low" ofType:@"json"] : [bundle pathForResource:@"beauty_shape" ofType:@"json"];
    NSArray<NSDictionary *> *shapeData = [NSJSONSerialization JSONObjectWithData:[NSData dataWithContentsOfFile:shapePath] options:NSJSONReadingMutableContainers error:nil];
    NSMutableArray *shapes = [[NSMutableArray alloc] init];
    for (NSDictionary *dictionary in shapeData) {
        FUBeautyShapeModel *model = [[FUBeautyShapeModel alloc] init];
        [model setValuesForKeysWithDictionary:dictionary];
        [shapes addObject:model];
    }
    return [shapes copy];
}

#pragma mark - Getters

- (BOOL)isDefaultValue {
    for (FUBeautyShapeModel *shape in self.beautyShapes) {
        int currentIntValue = shape.defaultValueInMiddle ? (int)(shape.currentValue * 100 - 50) : (int)(shape.currentValue * 100);
        int defaultIntValue = shape.defaultValueInMiddle ? (int)(shape.defaultValue * 100 - 50) : (int)(shape.defaultValue * 100);
        if (currentIntValue != defaultIntValue) {
            return NO;
        }
    }
    return YES;
}

@end
