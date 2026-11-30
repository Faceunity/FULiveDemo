//
//  FUCustomizeShapeView.m
//  FULiveDemo
//
//  Created by 项林平 on 2022/7/8.
//

#import "FUCustomizeShapeView.h"
#import "FUStyleModel.h"

#import <FUBeautyComponent/FUBeautyComponent.h>

static NSString * const kFUCustomizeShapeCellIdentifier = @"FUCustomizeShapeCell";

@interface FUCustomizeShapeView ()<UICollectionViewDataSource, UICollectionViewDelegate>

@property (nonatomic, strong) UICollectionView *shapeCollectionView;
/// 程度调节
@property (nonatomic, strong) FUSlider *slider;
/// 恢复按钮
@property (nonatomic, strong) UIButton *backButton;

@property (nonatomic, strong) UISwitch *effectSwitch;

@property (nonatomic, strong) UILabel *effectTipLabel;
@property (nonatomic, strong) UIView *verticalLine;
@property (nonatomic, strong) NSLayoutConstraint *collectionLeadingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *faceThinningLeadingConstraint;
@property (nonatomic, assign) BOOL showingFaceThinning;
@property (nonatomic, copy) NSArray<NSNumber *> *displayedShapeIndices;
@property (nonatomic, assign, readonly) NSUInteger selectedCollectionIndex;

@property (nonatomic, strong) FUCustomizeShapeViewModel *viewModel;

@end

@implementation FUCustomizeShapeView

#pragma mark - Initializer

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithFrame:frame viewModel:[[FUCustomizeShapeViewModel alloc] init]];
}

- (instancetype)initWithFrame:(CGRect)frame viewModel:(FUCustomizeShapeViewModel *)viewModel {
    self = [super initWithFrame:frame];
    if (self) {
        self.viewModel = viewModel;
        self.displayedShapeIndices = [self shapeIndicesForCurrentPage];
        [self configureUI];
        [self refreshSubviews];
    }
    return self;
}

#pragma mark - UI

- (void)configureUI {
    UIBlurEffect *effect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleDark];
    UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:effect];
    effectView.frame = CGRectMake(0, 0, CGRectGetWidth(self.frame), CGRectGetHeight(self.frame));
    [self addSubview:effectView];
    
    [self addSubview:self.slider];
    
    [self addSubview:self.backButton];
    NSLayoutConstraint *backLeadingConstraint = [NSLayoutConstraint constraintWithItem:self.backButton attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeLeading multiplier:1 constant:16];
    NSLayoutConstraint *backTopConstraint = [NSLayoutConstraint constraintWithItem:self.backButton attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTop multiplier:1 constant:56];
    NSLayoutConstraint *backWidthConstraint = [NSLayoutConstraint constraintWithItem:self.backButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:24];
    NSLayoutConstraint *backHeightConstraint = [NSLayoutConstraint constraintWithItem:self.backButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:63];
    [self addConstraints:@[backLeadingConstraint, backTopConstraint]];
    [self.backButton addConstraints:@[backWidthConstraint, backHeightConstraint]];
    
    [self addSubview:self.effectSwitch];
    NSLayoutConstraint *effectLeadingConstraint = [NSLayoutConstraint constraintWithItem:self.effectSwitch attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self.backButton attribute:NSLayoutAttributeTrailing multiplier:1 constant:25];
    NSLayoutConstraint *effectTopConstraint = [NSLayoutConstraint constraintWithItem:self.effectSwitch attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTop multiplier:1 constant:62];
    [self addConstraints:@[effectLeadingConstraint, effectTopConstraint]];
    
    [self addSubview:self.effectTipLabel];
    NSLayoutConstraint *tipCenterXConstraint = [NSLayoutConstraint constraintWithItem:self.effectTipLabel attribute:NSLayoutAttributeCenterX relatedBy:NSLayoutRelationEqual toItem:self.effectSwitch attribute:NSLayoutAttributeCenterX multiplier:1 constant:2];
    NSLayoutConstraint *tipTopConstraint = [NSLayoutConstraint constraintWithItem:self.effectTipLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTop multiplier:1 constant:104];
    NSLayoutConstraint *tipHeightConstraint = [NSLayoutConstraint constraintWithItem:self.effectTipLabel attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:18];
    [self addConstraints:@[tipCenterXConstraint, tipTopConstraint]];
    [self.effectTipLabel addConstraint:tipHeightConstraint];
    
    // 分割线
    UIView *verticalLine = [[UIView alloc] init];
    self.verticalLine = verticalLine;
    verticalLine.backgroundColor = [UIColor colorWithWhite:1 alpha:0.2];
    verticalLine.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:verticalLine];
    NSLayoutConstraint *lineLeadingConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self.effectSwitch attribute:NSLayoutAttributeTrailing multiplier:1 constant:13];
    NSLayoutConstraint *lineTopConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTop multiplier:1 constant:68];
    NSLayoutConstraint *lineWidthConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:0.5];
    NSLayoutConstraint *lineHeightConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:20];
    [self addConstraints:@[lineLeadingConstraint, lineTopConstraint]];
    [verticalLine addConstraints:@[lineWidthConstraint, lineHeightConstraint]];
    
    [self addSubview:self.shapeCollectionView];
    NSLayoutConstraint *collectionLeadingConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:verticalLine attribute:NSLayoutAttributeTrailing multiplier:1 constant:0];
    self.collectionLeadingConstraint = collectionLeadingConstraint;
    self.faceThinningLeadingConstraint = [self.shapeCollectionView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:50];
    NSLayoutConstraint *collectionTrailingConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTrailing multiplier:1 constant:0];
    NSLayoutConstraint *collectionTopConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTop multiplier:1 constant:53];
    NSLayoutConstraint *collectionHeightConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:78];
    [self addConstraints:@[collectionLeadingConstraint, collectionTrailingConstraint, collectionTopConstraint]];
    [self.shapeCollectionView addConstraint:collectionHeightConstraint];
}

- (void)refreshSubviews {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self refreshSubviews]; });
        return;
    }
    if (self.showingFaceThinning && self.viewModel.selectedIndex < 0) {
        self.showingFaceThinning = NO;
        return;
    }
    self.slider.hidden = self.viewModel.selectedIndex < 0 || self.viewModel.selectedIndex >= self.viewModel.shapes.count || self.viewModel.isEffectDisabled;
    if (!self.slider.hidden) {
        self.slider.hidden = [self.viewModel devicePerformanceLevelAtIndex:self.viewModel.selectedIndex] > self.viewModel.performanceLevel;
        self.slider.bidirection = [self.viewModel isDefaultValueInMiddleAtIndex:self.viewModel.selectedIndex];
        self.slider.value = [self.viewModel currentValueAtIndex:self.viewModel.selectedIndex];
    }
    self.effectSwitch.on = !self.viewModel.isEffectDisabled;
    self.effectTipLabel.text = self.viewModel.isEffectDisabled ? FULocalizedString(@"关闭") : FULocalizedString(@"开启");
    self.displayedShapeIndices = [self shapeIndicesForCurrentPage];
    [self.shapeCollectionView reloadData];
    [self restoreCollectionSelection];
}

- (NSArray<NSNumber *> *)shapeIndicesForCurrentPage {
    NSMutableArray<NSNumber *> *indices = [NSMutableArray array];
    [self.viewModel.shapes enumerateObjectsUsingBlock:^(FUStyleShapeModel *shape, NSUInteger index, BOOL *stop) {
        if (self.showingFaceThinning ? FUStyleShapeIsFaceThinning(shape.type) :
            (!FUStyleShapeIsFaceThinning(shape.type) || shape.type == FUStyleCustomizingShapeTypeCheekThinning)) {
            [indices addObject:@(index)];
        }
    }];
    return indices;
}

- (NSUInteger)selectedCollectionIndex {
    NSInteger selectedIndex = self.viewModel.selectedIndex;
    if (selectedIndex < 0 || selectedIndex >= self.viewModel.shapes.count) {
        return NSNotFound;
    }
    if (!self.showingFaceThinning && FUStyleShapeIsFaceThinning(self.viewModel.shapes[selectedIndex].type)) {
        selectedIndex = [self.viewModel.shapes indexOfObjectPassingTest:^BOOL(FUStyleShapeModel *shape, NSUInteger index, BOOL *stop) {
            return shape.type == FUStyleCustomizingShapeTypeCheekThinning;
        }];
    }
    return [self.displayedShapeIndices indexOfObject:@(selectedIndex)];
}

- (void)restoreCollectionSelection {
    NSUInteger index = self.selectedCollectionIndex;
    if (index != NSNotFound) {
        [self.shapeCollectionView selectItemAtIndexPath:[NSIndexPath indexPathForItem:index inSection:0] animated:NO scrollPosition:UICollectionViewScrollPositionNone];
    }
}

- (void)setShowingFaceThinning:(BOOL)showingFaceThinning {
    if (_showingFaceThinning == showingFaceThinning) {
        return;
    }
    _showingFaceThinning = showingFaceThinning;
    if (showingFaceThinning || self.viewModel.selectedIndex >= 0) {
        self.viewModel.selectedIndex = self.viewModel.selectedFaceThinningIndex;
    }
    // Reload the new data source before constraint activation can trigger layout.
    [self refreshSubviews];
    self.effectSwitch.hidden = showingFaceThinning;
    self.effectTipLabel.hidden = showingFaceThinning;
    self.verticalLine.hidden = showingFaceThinning;
    self.collectionLeadingConstraint.active = NO;
    self.faceThinningLeadingConstraint.active = showingFaceThinning;
    self.collectionLeadingConstraint.active = !showingFaceThinning;
    [self.shapeCollectionView layoutIfNeeded];
    [self.shapeCollectionView setContentOffset:CGPointZero animated:NO];
    if (self.faceThinningNavigationHandler) {
        self.faceThinningNavigationHandler(showingFaceThinning);
    }
}

#pragma mark - Event response

- (void)showFaceThinning {
    if (!self.viewModel.isEffectDisabled) {
        self.showingFaceThinning = YES;
    }
}


- (void)sliderValueChanged {
    [self.viewModel setShapeValue:self.slider.value];
}

- (void)sliderChangeEnded {
    [self refreshSubviews];
}

- (void)backAction {
    if (self.showingFaceThinning) {
        self.showingFaceThinning = NO;
        return;
    }
    if (self.backHandler) {
        self.backHandler();
    }
}

- (void)effectChanged {
    self.effectTipLabel.text = self.effectSwitch.isOn ? FULocalizedString(@"开启") : FULocalizedString(@"关闭");
    self.viewModel.effectDisabled = !self.effectSwitch.isOn;
    self.viewModel.selectedIndex = -1;
    !self.effectStatusChangeHander ?: self.effectStatusChangeHander(self.viewModel.effectDisabled);
    if (self.viewModel.effectDisabled) {
        [FUTipHUD showTips:FULocalizedString(@"turn_off_shape_effect_tips") dismissWithDelay:1.5];
    }
    [self refreshSubviews];
}

#pragma mark - Collection view data source

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.displayedShapeIndices.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    FUCustomizeShapeCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kFUCustomizeShapeCellIdentifier forIndexPath:indexPath];
    NSBundle *beautyBundle = [NSBundle bundleForClass:[FUBeautyComponentManager class]];
    NSInteger shapeIndex = self.displayedShapeIndices[indexPath.item].integerValue;
    FUStyleShapeModel *shape = self.viewModel.shapes[shapeIndex];
    BOOL isCategory = !self.showingFaceThinning && shape.type == FUStyleCustomizingShapeTypeCheekThinning;
    NSString *name = isCategory ? @"瘦脸" : shape.name;
    NSString *title = [beautyBundle localizedStringForKey:name value:nil table:@"FUBeautyComponent"];
    cell.textLabel.text = title;
    cell.textLabel.hidden = isCategory;
    cell.disclosureButton.hidden = !isCategory;
    [cell.disclosureButton setTitle:title forState:UIControlStateNormal];
    [cell.disclosureButton addTarget:self action:@selector(showFaceThinning) forControlEvents:UIControlEventTouchUpInside];
    cell.imageName = name;
    cell.defaultValue = shape.defaultValue;
    cell.currentValue = shape.currentValue;
    cell.defaultInMiddle = shape.defaultValueInMiddle;
    if (isCategory) {
        cell.currentValue = 0;
        for (FUStyleShapeModel *face in self.viewModel.shapes) {
            if (FUStyleShapeIsFaceThinning(face.type)) {
                cell.currentValue += face.currentValue;
            }
        }
    }
    if (self.viewModel.isEffectDisabled) {
        // 直接禁用
        cell.disabled = YES;
    } else {
        // 判断特效设备性能等级要求是否高于当前设备性能等级
        FUDevicePerformanceLevel level = [FURenderKit devicePerformanceLevel];
        cell.disabled = !isCategory && shape.performanceLevel > level;
    }
    cell.selected = indexPath.item == self.selectedCollectionIndex;

    return cell;
}

#pragma mark - Collection view delegate

- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    BOOL should = YES;
    if (self.viewModel.isEffectDisabled) {
        should = NO;
    } else {
        FUStyleShapeModel *shape = self.viewModel.shapes[self.displayedShapeIndices[indexPath.item].integerValue];
        if (!self.showingFaceThinning && shape.type == FUStyleCustomizingShapeTypeCheekThinning) {
            shape = self.viewModel.shapes[self.viewModel.selectedFaceThinningIndex];
        }
        if (shape.performanceLevel > self.viewModel.performanceLevel) {
            NSBundle *beautyBundle = [NSBundle bundleForClass:[FUBeautyComponentManager class]];
            NSString *name = [beautyBundle localizedStringForKey:shape.name value:nil table:@"FUBeautyComponent"];
            NSString *tipKey = shape.performanceLevel == FUDevicePerformanceLevelVeryHigh ? @"功能仅支持iPhoneXR及以上机型使用" : @"该功能只支持在高端机上使用";
            [FUTipHUD showTips:[NSString stringWithFormat:FULocalizedString(tipKey), name] dismissWithDelay:1];
            should = NO;
        }
    }
    if (!should) {
        // 刷新视图
        [self.shapeCollectionView reloadData];
        [self restoreCollectionSelection];
    }
    return should;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger shapeIndex = self.displayedShapeIndices[indexPath.item].integerValue;
    FUStyleShapeModel *shape = self.viewModel.shapes[shapeIndex];
    if (!self.showingFaceThinning && shape.type == FUStyleCustomizingShapeTypeCheekThinning) {
        shapeIndex = self.viewModel.selectedFaceThinningIndex;
    }
    self.viewModel.selectedIndex = shapeIndex;
    [self refreshSubviews];
}

#pragma mark - Getters

- (UICollectionView *)shapeCollectionView {
    if (!_shapeCollectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.itemSize = CGSizeMake(44, 74);
        layout.minimumLineSpacing = 22;
        layout.minimumInteritemSpacing = 0;
        layout.sectionInset = UIEdgeInsetsMake(2, 12, 2, 12);
        _shapeCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _shapeCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
        _shapeCollectionView.backgroundColor = [UIColor clearColor];
        _shapeCollectionView.showsVerticalScrollIndicator = NO;
        _shapeCollectionView.showsHorizontalScrollIndicator = NO;
        _shapeCollectionView.dataSource = self;
        _shapeCollectionView.delegate = self;
        [_shapeCollectionView registerClass:[FUCustomizeShapeCell class] forCellWithReuseIdentifier:kFUCustomizeShapeCellIdentifier];
    }
    return _shapeCollectionView;
}

- (UIButton *)backButton {
    if (!_backButton) {
        _backButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, 24, 63)];
        _backButton.layer.masksToBounds = YES;
        _backButton.layer.cornerRadius = 4.f;
        [_backButton setBackgroundImage:[UIImage imageWithColor:[UIColor colorWithWhite:1 alpha:0.16]] forState:UIControlStateNormal];
        [_backButton setImage:[UIImage imageNamed:@"style_customizing_back"] forState:UIControlStateNormal];
        NSBundle *beautyBundle = [NSBundle bundleForClass:[FUBeautyComponentManager class]];
        _backButton.accessibilityLabel = [beautyBundle localizedStringForKey:@"返回" value:nil table:@"FUBeautyComponent"];
        [_backButton addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
        _backButton.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _backButton;
}

- (UISwitch *)effectSwitch {
    if (!_effectSwitch) {
        _effectSwitch = [[UISwitch alloc] init];
        _effectSwitch.thumbTintColor = [UIColor whiteColor];
        _effectSwitch.onTintColor = FUColorFromHex(0x5EC7FE);
        _effectSwitch.backgroundColor = [UIColor colorWithWhite:0 alpha:0.56];
        _effectSwitch.layer.cornerRadius = CGRectGetHeight(_effectSwitch.frame) / 2.f;
        _effectSwitch.transform = CGAffineTransformMakeScale(0.8, 0.8);
        _effectSwitch.translatesAutoresizingMaskIntoConstraints = NO;
        [_effectSwitch addTarget:self action:@selector(effectChanged) forControlEvents:UIControlEventValueChanged];
    }
    return _effectSwitch;
}

- (UILabel *)effectTipLabel {
    if (!_effectTipLabel) {
        _effectTipLabel = [[UILabel alloc] init];
        _effectTipLabel.textColor = [UIColor whiteColor];
        _effectTipLabel.font = [UIFont systemFontOfSize:10 weight:UIFontWeightMedium];
        _effectTipLabel.text = FULocalizedString(@"开启");
        _effectTipLabel.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _effectTipLabel;
}

-(FUSlider *)slider {
    if (!_slider) {
        _slider = [[FUSlider alloc] initWithFrame:CGRectMake(56, 16, CGRectGetWidth(self.frame) - 116, 30)];
        _slider.hidden = YES;
        [_slider addTarget:self action:@selector(sliderValueChanged) forControlEvents:UIControlEventValueChanged];
        [_slider addTarget:self action:@selector(sliderChangeEnded) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
    }
    return _slider;
}


@end

@interface FUCustomizeShapeCell ()

@property (nonatomic, strong) UIImageView *imageView;

@property (nonatomic, strong) UILabel *textLabel;
@property (nonatomic, strong) UIButton *disclosureButton;

@end

@implementation FUCustomizeShapeCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self.contentView addSubview:self.imageView];
        NSLayoutConstraint *imageTop = [NSLayoutConstraint constraintWithItem:self.imageView attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self.contentView attribute:NSLayoutAttributeTop multiplier:1 constant:0];
        NSLayoutConstraint *imageLeading = [NSLayoutConstraint constraintWithItem:self.imageView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self.contentView attribute:NSLayoutAttributeLeading multiplier:1 constant:0];
        NSLayoutConstraint *imageTrailing = [NSLayoutConstraint constraintWithItem:self.imageView attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:self.contentView attribute:NSLayoutAttributeTrailing multiplier:1 constant:0];
        NSLayoutConstraint *imageHeight = [NSLayoutConstraint constraintWithItem:self.imageView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:self.imageView attribute:NSLayoutAttributeWidth multiplier:1 constant:0];
        [self.contentView addConstraints:@[imageTop, imageLeading, imageTrailing]];
        [self.imageView addConstraint:imageHeight];
        
        [self.contentView addSubview:self.textLabel];
        NSLayoutConstraint *textTop = [NSLayoutConstraint constraintWithItem:self.textLabel attribute:NSLayoutAttributeTop relatedBy:NSLayoutRelationEqual toItem:self.imageView attribute:NSLayoutAttributeBottom multiplier:1 constant:7];
        NSLayoutConstraint *textLeading = [NSLayoutConstraint constraintWithItem:self.textLabel attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self.contentView attribute:NSLayoutAttributeLeading multiplier:1 constant:0];
        NSLayoutConstraint *textTrailing = [NSLayoutConstraint constraintWithItem:self.textLabel attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:self.contentView attribute:NSLayoutAttributeTrailing multiplier:1 constant:0];
        [self.contentView addConstraints:@[textTop, textLeading, textTrailing]];
        [self.textLabel.heightAnchor constraintEqualToConstant:18].active = YES;
        [self.contentView addSubview:self.disclosureButton];
        [NSLayoutConstraint activateConstraints:@[
            [self.disclosureButton.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
            [self.disclosureButton.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
            [self.disclosureButton.centerYAnchor constraintEqualToAnchor:self.textLabel.centerYAnchor],
            [self.disclosureButton.heightAnchor constraintEqualToConstant:24]
        ]];
    }
    return self;
}

- (void)setDisabled:(BOOL)disabled {
    _disabled = disabled;
    self.imageView.alpha = disabled ? 0.6 : 1;
    self.textLabel.alpha = disabled ? 0.6 : 1;
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    NSBundle *beautyBundle = [NSBundle bundleForClass:[FUBeautyComponentManager class]];
    if (self.disabled) {
        self.imageView.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@-0", self.imageName] inBundle:beautyBundle compatibleWithTraitCollection:nil];
        self.textLabel.textColor = [UIColor whiteColor];
    } else {
        BOOL changed = NO;
        if (self.defaultInMiddle) {
            changed = fabs(self.currentValue - 0.5) > 0.01;
        }else{
            changed = self.currentValue > 0.01;
        }
        if (selected) {
            self.imageView.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@-%d", self.imageName, changed ? 3 : 2] inBundle:beautyBundle compatibleWithTraitCollection:nil];
            self.textLabel.textColor = [UIColor colorWithRed:94/255.f green:199/255.f blue:254/255.f alpha:1];
        } else {
            self.imageView.image = [UIImage imageNamed:[NSString stringWithFormat:@"%@-%d", self.imageName, changed ? 1 : 0] inBundle:beautyBundle compatibleWithTraitCollection:nil];
            self.textLabel.textColor = [UIColor whiteColor];
        }
    }
    self.disclosureButton.selected = selected && !self.disabled;
    self.disclosureButton.enabled = !self.disabled;
    self.disclosureButton.tintColor = self.textLabel.textColor;
    self.disclosureButton.alpha = self.textLabel.alpha;
}

- (UIButton *)disclosureButton {
    if (!_disclosureButton) {
        _disclosureButton = [UIButton buttonWithType:UIButtonTypeCustom];
        _disclosureButton.translatesAutoresizingMaskIntoConstraints = NO;
        _disclosureButton.hidden = YES;
        _disclosureButton.titleLabel.font = [UIFont systemFontOfSize:10];
        [_disclosureButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_disclosureButton setTitleColor:[UIColor colorWithRed:94/255.f green:199/255.f blue:254/255.f alpha:1] forState:UIControlStateSelected];
        [_disclosureButton setImage:FUCommonUIDisclosureImage() forState:UIControlStateNormal];
        _disclosureButton.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
        _disclosureButton.imageEdgeInsets = UIEdgeInsetsMake(0, 3, 0, -3);
    }
    return _disclosureButton;
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _imageView;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.font = [UIFont systemFontOfSize:10];
        _textLabel.textColor = [UIColor whiteColor];
        _textLabel.textAlignment = NSTextAlignmentCenter;
        _textLabel.adjustsFontSizeToFitWidth = YES;
        _textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _textLabel;
}

@end

