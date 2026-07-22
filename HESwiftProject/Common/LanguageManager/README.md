#  多语言适配


## 多语言方案实践
### 可参考实践项目：
- Game.ly (包含xib适配，App语言跟随系统语言)
- Lago (App语言用户可设置)

### 可参考链接：
- https://www.jianshu.com/p/4fcf4a6710a1
- https://segmentfault.com/a/1190000042228854
- https://www.jianshu.com/p/8ba6c4d520f8 （UICollectionView/UIScrollView适配RTL）
- https://www.fatbobman.com/posts/localizationApp-1/ (包含SwiftUI适配)



## 代码方面的适配
1. UI尽可能使用约束布局，约束布局使用`leading/trailing`(自适应RTLLayout)，不要用`left/right`

2. AppDelegate文件中 `application: didFinishLaunchingWithOptions:` 函数里适配
```
 if HELanguageManager.shared.isRTLLayout() {
     UIView.appearance().semanticContentAttribute = .forceRightToLeft
     UISearchBar.appearance().semanticContentAttribute = .forceRightToLeft
 } else {
     UIView.appearance().semanticContentAttribute = .forceLeftToRight
     UISearchBar.appearance().semanticContentAttribute = .forceLeftToRight
 }
```

3. 自定义基类的`UINavigationController` 的`init`或`viewDidLoad`中调用
```
 // navigationBar 的滑动返回手势，会根据当前系统语言做 RTL 处理。对于我们常用的 LTR 场景，是右滑返回。在 RTL 场景下是左滑返回。对于应用内自定义语言的场景，设置UIView.appearance().semanticContentAttribute不会改变这个手势，还需要设置UINavigationController.view.semanticContentAttribute
 if HELanguageManager.shared.isRTLLayout() {
     self.navigationBar.semanticContentAttribute = .forceRightToLeft
     self.view.semanticContentAttribute = .forceRightToLeft
 } else {
     self.navigationBar.semanticContentAttribute = .forceLeftToRight
     self.view.semanticContentAttribute = .forceLeftToRight
 }
```

4. 适配带有方向的UIImage，见 UIImage+RTLLayout.swift。
    可以考虑使用自定义的加载图片方法，在自定义方法中统一适配。
    
5. 适配`label.textAlignment`，通过hook统一适配，见 UILabel+RTLLayout.m，由于设置 textAlignment 无法对 AttributeString 生效，所以 AttributeString 需要单独处理。

6. 适配UIButton的`contentEdgeInsets/titleEdgeInsets/imageEdgeInsets`，通过hook统一适配，见 UIButton+RTLLayout.m

7. UICollectionView，默认会适配RTLLayout，自定义Layout的需要在UICollectionViewFlowLayout子类，重写var flipsHorizontallyInOppositeLayoutDirection: Bool
    ```
    override var flipsHorizontallyInOppositeLayoutDirection: Bool {
        return HELanguageManager.shared.isRTLLayout() ? true : false
    }
    ```

8. UIScrollView适配RTLLayout
```
    scrollView.transform = CGAffineTransform(rotationAngle: Double.pi)
    for subview in scrollView.subviews {
        subview.transform = CGAffineTransform(rotationAngle: Double.pi)
    }
```

9. xib适配多语言，参考Game.ly项目

10. 切换语言
```
    @objc private func confirmAction(_ sender: UIButton) {
        guard let button = selectedButton else { return }
        let index = button.tag - buttonTag
        let language = languageConfigs[index].language
        LanguageManager.shared.setNewLanguageBundle(languageStr: language.rawValue)
        
        // 重置根视图
        ToastHUD.show()
        if LanguageManager.shared.isRTLLayout() {
            UIView.appearance().semanticContentAttribute = .forceRightToLeft
        } else {
            UIView.appearance().semanticContentAttribute = .forceLeftToRight
        }
        UIApplication.shared.keyWindow?.rootViewController = StartUpTool.getRootController()
        ToastHUD.dismiss()
    }
```

11. 字符串文件定义规范
    - Localizable.string文件里字符串的key建议统一使用英文，添加统一前缀 e.g.  he_name
    - 添加字符串时可以先搜索下看是否已有，避免重复添加
    - 特别注意有些涉及语法的文案，应是一个整体的文案，不能切割成多段 e.g.
    ```
    "sign_for_days" = "Sign for %d days";
    let day = 2
    let str = String(format: localizable("sign_for_days"), day)
    ```
    - %@对应String类型，%d对应Int类型，%f对应Double类型

        
12. InfoPlist.strings   对应 Info.plist 的字符串文件。通常用于 app 名称、权限警告提示等内容的本地化。
    我们需要本地化的配置无需一定要出现在 info 或 Info.plist 中，只要我们在 InfoPlist.strings 中对其进行了本地化键值对设定，app 将会优先采用该设定。通常我们会在 InfoPlist.strings 中进行本地化的除了 app 的名称CFBundleDisplayName外，还有CFBundleName、CFBundleShortVersionString、NSHumanReadableCopyright以及各种系统权限的申请描述，比如NSAppleMusicUsageDescription、NSCameraUsageDescription等。更多关于 info.plist 参数的内容请查看

13. 输入框的光标方向，试试UITextField.textAlignment?
