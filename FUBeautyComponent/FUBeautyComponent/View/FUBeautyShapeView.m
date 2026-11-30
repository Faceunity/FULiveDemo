//
//  FUBeautyShapeView.m
//  FUBeautyComponent
//
//  Created by 项林平 on 2022/7/8.
//

#import "FUBeautyShapeView.h"
#import "FUBeautyDefine.h"

#import <FUCommonUIComponent/FUCommonUIComponent.h>

static NSString * const kFUBeautyShapeCellIdentifier = @"FUBeautyShapeCell";

@interface FUBeautyShapeView ()<UICollectionViewDataSource, UICollectionViewDelegate>

@property (nonatomic, strong) UICollectionView *shapeCollectionView;
/// 程度调节
@property (nonatomic, strong) FUSlider *slider;
/// 恢复按钮
@property (nonatomic, strong) FUSquareButton *recoverButton;
@property (nonatomic, strong) UIButton *backButton;
@property (nonatomic, strong) UIView *verticalLine;
@property (nonatomic, strong) NSLayoutConstraint *collectionLeadingConstraint;
@property (nonatomic, assign) BOOL showingFaceThinning;
@property (nonatomic, copy) NSArray<NSNumber *> *displayedShapeIndices;
@property (nonatomic, assign, readonly) NSUInteger selectedCollectionIndex;

@property (nonatomic, strong) FUBeautyShapeViewModel *viewModel;

@end

@implementation FUBeautyShapeView

#pragma mark - Initializer

- (instancetype)initWithFrame:(CGRect)frame {
    return [self initWithFrame:frame viewModel:[[FUBeautyShapeViewModel alloc] init]];
}

- (instancetype)initWithFrame:(CGRect)frame viewModel:(FUBeautyShapeViewModel *)viewModel {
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
    [self addSubview:self.recoverButton];
    NSLayoutConstraint *recoverLeadingConstraint = [NSLayoutConstraint constraintWithItem:self.recoverButton attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeLeading multiplier:1 constant:17];
    NSLayoutConstraint *recoverBottomConstraint = [NSLayoutConstraint constraintWithItem:self.recoverButton attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeBottom multiplier:1 constant:-6];
    NSLayoutConstraint *recoverWidthConstraint = [NSLayoutConstraint constraintWithItem:self.recoverButton attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:44];
    NSLayoutConstraint *recoverHeightConstraint = [NSLayoutConstraint constraintWithItem:self.recoverButton attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:74];
    
    [self addConstraints:@[recoverLeadingConstraint, recoverBottomConstraint]];
    [self.recoverButton addConstraints:@[recoverWidthConstraint, recoverHeightConstraint]];
    
    // 分割线
    UIView *verticalLine = [[UIView alloc] init];
    self.verticalLine = verticalLine;
    verticalLine.backgroundColor = [UIColor colorWithRed:229/255.f green:229/255.f blue:229/255.f alpha:0.2];
    verticalLine.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:verticalLine];
    NSLayoutConstraint *lineLeadingConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self.recoverButton attribute:NSLayoutAttributeTrailing multiplier:1 constant:14];
    NSLayoutConstraint *lineCenterYConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeCenterY relatedBy:NSLayoutRelationEqual toItem:self.recoverButton attribute:NSLayoutAttributeCenterY multiplier:1 constant:-15];
    NSLayoutConstraint *lineWidthConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeWidth relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:1];
    NSLayoutConstraint *lineHeightConstraint = [NSLayoutConstraint constraintWithItem:verticalLine attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:24];
    [self addConstraints:@[lineLeadingConstraint, lineCenterYConstraint]];
    [verticalLine addConstraints:@[lineWidthConstraint, lineHeightConstraint]];
    
    [self addSubview:self.shapeCollectionView];
    NSLayoutConstraint *collectionLeadingConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeLeading relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeLeading multiplier:1 constant:76];
    self.collectionLeadingConstraint = collectionLeadingConstraint;
    NSLayoutConstraint *collectionTrailingConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeTrailing relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeTrailing multiplier:1 constant:0];
    NSLayoutConstraint *collectionBottomConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationEqual toItem:self attribute:NSLayoutAttributeBottom multiplier:1 constant:0];
    NSLayoutConstraint *collectionHeightConstraint = [NSLayoutConstraint constraintWithItem:self.shapeCollectionView attribute:NSLayoutAttributeHeight relatedBy:NSLayoutRelationEqual toItem:nil attribute:NSLayoutAttributeNotAnAttribute multiplier:1 constant:98];
    [self addConstraints:@[collectionLeadingConstraint, collectionTrailingConstraint, collectionBottomConstraint]];
    [self.shapeCollectionView addConstraint:collectionHeightConstraint];

    self.backButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.backButton.translatesAutoresizingMaskIntoConstraints = NO;
    self.backButton.backgroundColor = [UIColor colorWithWhite:1 alpha:0.16];
    self.backButton.layer.cornerRadius = 4;
    [self.backButton setImage:FUBeautyImageNamed(@"face_thinning_back") forState:UIControlStateNormal];
    self.backButton.accessibilityLabel = FUBeautyStringWithKey(@"返回");
    [self.backButton addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    self.backButton.hidden = YES;
    [self addSubview:self.backButton];
    [NSLayoutConstraint activateConstraints:@[
        [self.backButton.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
        [self.backButton.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-15],
        [self.backButton.widthAnchor constraintEqualToConstant:24],
        [self.backButton.heightAnchor constraintEqualToConstant:63]
    ]];
}

- (void)refreshSubviews {
    if (![NSThread isMainThread]) {
        dispatch_async(dispatch_get_main_queue(), ^{ [self refreshSubviews]; });
        return;
    }
    if (self.viewModel.isDefaultValue) {
        self.recoverButton.alpha = 0.6;
        self.recoverButton.userInteractionEnabled = NO;
    } else {
        self.recoverButton.alpha = 1;
        self.recoverButton.userInteractionEnabled = YES;
    }
    self.slider.hidden = self.viewModel.selectedIndex < 0 || self.viewModel.selectedIndex >= self.viewModel.beautyShapes.count;
    if (!self.slider.hidden) {
        self.slider.bidirection = self.viewModel.beautyShapes[self.viewModel.selectedIndex].defaultValueInMiddle;
        self.slider.value = self.viewModel.beautyShapes[self.viewModel.selectedIndex].currentValue;
    }
    self.displayedShapeIndices = [self shapeIndicesForCurrentPage];
    [self.shapeCollectionView reloadData];
    [self restoreCollectionSelection];
}

- (NSArray<NSNumber *> *)shapeIndicesForCurrentPage {
    NSMutableArray<NSNumber *> *indices = [NSMutableArray array];
    [self.viewModel.beautyShapes enumerateObjectsUsingBlock:^(FUBeautyShapeModel *shape, NSUInteger index, BOOL *stop) {
        if (self.showingFaceThinning ? FUBeautyShapeIsFaceThinning(shape.type) :
            (!FUBeautyShapeIsFaceThinning(shape.type) || shape.type == FUBeautyShapeCheekThinning)) {
            [indices addObject:@(index)];
        }
    }];
    return indices;
}

- (NSUInteger)selectedCollectionIndex {
    NSInteger selectedIndex = self.viewModel.selectedIndex;
    if (selectedIndex < 0 || selectedIndex >= self.viewModel.beautyShapes.count) {
        return NSNotFound;
    }
    if (!self.showingFaceThinning && FUBeautyShapeIsFaceThinning(self.viewModel.beautyShapes[selectedIndex].type)) {
        selectedIndex = [self.viewModel.beautyShapes indexOfObjectPassingTest:^BOOL(FUBeautyShapeModel *shape, NSUInteger index, BOOL *stop) {
            return shape.type == FUBeautyShapeCheekThinning;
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
    self.viewModel.selectedIndex = self.viewModel.selectedFaceThinningIndex;
    // Reload the new data source before layout changes can request old index paths.
    [self refreshSubviews];
    self.recoverButton.hidden = showingFaceThinning;
    self.verticalLine.hidden = showingFaceThinning;
    self.backButton.hidden = !showingFaceThinning;
    self.collectionLeadingConstraint.constant = showingFaceThinning ? 50 : 76;
    UICollectionViewFlowLayout *layout = (UICollectionViewFlowLayout *)self.shapeCollectionView.collectionViewLayout;
    layout.minimumLineSpacing = showingFaceThinning ? MIN(22, MAX(8, (CGRectGetWidth(self.bounds) - 258) / 3)) : 22;
    [self.shapeCollectionView layoutIfNeeded];
    [self.shapeCollectionView setContentOffset:CGPointZero animated:NO];
    if (self.faceThinningNavigationHandler) {
        self.faceThinningNavigationHandler(showingFaceThinning);
    }
}

#pragma mark - Event response

- (void)showFaceThinning {
    self.showingFaceThinning = YES;
}

- (void)backAction {
    self.showingFaceThinning = NO;
}

- (void)recoverAction {
    [FUAlertManager showAlertWithTitle:nil message:FUBeautyStringWithKey(@"是否将所有参数恢复到默认值") cancel:FUBeautyStringWithKey(@"取消") confirm:FUBeautyStringWithKey(@"确定") inController:nil confirmHandler:^{
        [self.viewModel recoverAllShapeValuesToDefault];
        [self refreshSubviews];
    } cancelHandler:nil];
}

- (void)sliderValueChanged {
    [self.viewModel setShapeValue:self.slider.value];
}

- (void)sliderChangeEnded {
    [self refreshSubviews];
}

#pragma mark - Collection view data source

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.displayedShapeIndices.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    FUBeautyShapeCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kFUBeautyShapeCellIdentifier forIndexPath:indexPath];
    NSInteger shapeIndex = self.displayedShapeIndices[indexPath.item].integerValue;
    FUBeautyShapeModel *shape = self.viewModel.beautyShapes[shapeIndex];
    BOOL isCategory = !self.showingFaceThinning && shape.type == FUBeautyShapeCheekThinning;
    NSString *title = FUBeautyStringWithKey(isCategory ? @"瘦脸" : shape.name);
    cell.textLabel.text = title;
    cell.textLabel.hidden = isCategory;
    cell.disclosureButton.hidden = !isCategory;
    [cell.disclosureButton setTitle:title forState:UIControlStateNormal];
    [cell.disclosureButton addTarget:self action:@selector(showFaceThinning) forControlEvents:UIControlEventTouchUpInside];
    cell.imageName = isCategory ? @"瘦脸" : shape.name;
    cell.defaultInMiddle = shape.defaultValueInMiddle;
    cell.defaultValue = shape.defaultValue;
    cell.currentValue = shape.currentValue;
    if (isCategory) {
        cell.currentValue = 0;
        for (FUBeautyShapeModel *face in self.viewModel.beautyShapes) {
            if (FUBeautyShapeIsFaceThinning(face.type)) {
                cell.currentValue += face.currentValue;
            }
        }
    }
    // 判断特效设备性能等级要求是否高于当前设备性能等级
    FUDevicePerformanceLevel level = [FURenderKit devicePerformanceLevel];
    cell.disabled = !isCategory && shape.performanceLevel > level;
    cell.selected = indexPath.item == self.selectedCollectionIndex;
    return cell;
}

#pragma mark - Collection view delegate

- (BOOL)collectionView:(UICollectionView *)collectionView shouldSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger shapeIndex = self.displayedShapeIndices[indexPath.item].integerValue;
    FUBeautyShapeModel *shape = self.viewModel.beautyShapes[shapeIndex];
    if (!self.showingFaceThinning && shape.type == FUBeautyShapeCheekThinning) {
        shape = self.viewModel.beautyShapes[self.viewModel.selectedFaceThinningIndex];
    }
    if (shape.performanceLevel > self.viewModel.performanceLevel) {
        NSString *tipKey = shape.performanceLevel == FUDevicePerformanceLevelVeryHigh ? @"功能仅支持iPhoneXR及以上机型使用" : @"该功能只支持在高端机上使用";
        [FUTipHUD showTips:[NSString stringWithFormat:FUBeautyStringWithKey(tipKey), FUBeautyStringWithKey(shape.name)] dismissWithDelay:1];
        [self.shapeCollectionView reloadData];
        [self restoreCollectionSelection];
        return NO;
    }
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    NSInteger shapeIndex = self.displayedShapeIndices[indexPath.item].integerValue;
    FUBeautyShapeModel *shape = self.viewModel.beautyShapes[shapeIndex];
    if (!self.showingFaceThinning && shape.type == FUBeautyShapeCheekThinning) {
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
        layout.minimumInteritemSpacing = 22;
        layout.sectionInset = UIEdgeInsetsMake(16, 16, 6, 16);
        _shapeCollectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _shapeCollectionView.translatesAutoresizingMaskIntoConstraints = NO;
        _shapeCollectionView.backgroundColor = [UIColor clearColor];
        _shapeCollectionView.showsVerticalScrollIndicator = NO;
        _shapeCollectionView.showsHorizontalScrollIndicator = NO;
        _shapeCollectionView.dataSource = self;
        _shapeCollectionView.delegate = self;
        [_shapeCollectionView registerClass:[FUBeautyShapeCell class] forCellWithReuseIdentifier:kFUBeautyShapeCellIdentifier];
    }
    return _shapeCollectionView;
}

- (FUSquareButton *)recoverButton {
    if (!_recoverButton) {
        _recoverButton = [[FUSquareButton alloc] initWithFrame:CGRectMake(0, 0, 44, 74)];
        [_recoverButton setTitle:FUBeautyStringWithKey(@"恢复") forState:UIControlStateNormal];
        [_recoverButton setImage:FUBeautyImageNamed(@"recover_item") forState:UIControlStateNormal];
        _recoverButton.alpha = 0.6;
        _recoverButton.userInteractionEnabled = NO;
        [_recoverButton addTarget:self action:@selector(recoverAction) forControlEvents:UIControlEventTouchUpInside];
        _recoverButton.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _recoverButton;
}

-(FUSlider *)slider {
    if (!_slider) {
        _slider = [[FUSlider alloc] initWithFrame:CGRectMake(56, 16, CGRectGetWidth(self.frame) - 116, FUBeautyFunctionSliderHeight)];
        _slider.hidden = YES;
        [_slider addTarget:self action:@selector(sliderValueChanged) forControlEvents:UIControlEventValueChanged];
        [_slider addTarget:self action:@selector(sliderChangeEnded) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside];
    }
    return _slider;
}

@end

@interface FUBeautyShapeCell ()

@property (nonatomic, strong) UIImageView *imageView;

@property (nonatomic, strong) UILabel *textLabel;
@property (nonatomic, strong) UIButton *disclosureButton;

@end

@implementation FUBeautyShapeCell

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
        NSLayoutConstraint *textBottom = [NSLayoutConstraint constraintWithItem:self.textLabel attribute:NSLayoutAttributeBottom relatedBy:NSLayoutRelationLessThanOrEqual toItem:self.contentView attribute:NSLayoutAttributeBottom multiplier:1 constant:0];
        [self.contentView addConstraints:@[textTop, textLeading, textTrailing, textBottom]];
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

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    if (self.disabled) {
        self.imageView.image = FUBeautyImageNamed([NSString stringWithFormat:@"%@-0", self.imageName]);
        self.imageView.alpha = 0.7;
        self.textLabel.alpha = 0.7;
        self.textLabel.textColor = [UIColor whiteColor];
    } else {
        self.imageView.alpha = 1;
        self.textLabel.alpha = 1;
        BOOL changed = NO;
        if (self.defaultInMiddle) {
            changed = fabs(self.currentValue - 0.5) > 0.01;
        }else{
            changed = self.currentValue > 0.01;
        }
        if (selected) {
            self.imageView.image = changed ? FUBeautyImageNamed([NSString stringWithFormat:@"%@-3", self.imageName]) :  FUBeautyImageNamed([NSString stringWithFormat:@"%@-2", self.imageName]);
            self.textLabel.textColor = [UIColor colorWithRed:94/255.f green:199/255.f blue:254/255.f alpha:1];
        } else {
            self.imageView.image = changed ? FUBeautyImageNamed([NSString stringWithFormat:@"%@-1", self.imageName]) : FUBeautyImageNamed([NSString stringWithFormat:@"%@-0", self.imageName]);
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
        _textLabel.numberOfLines = 2;
        _textLabel.adjustsFontSizeToFitWidth = YES;
        _textLabel.minimumScaleFactor = 0.8;
        _textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    }
    return _textLabel;
}

@end

