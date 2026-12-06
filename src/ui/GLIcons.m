#import "GLIcons.h"
#import <math.h>

// Each icon is drawn in a box of 24 x 24 units, scaled to the size.
static void GLAppendRoundedTriangle(UIBezierPath *path, CGPoint a, CGPoint b, CGPoint c, CGFloat radius) {
    CGPoint vertices[] = { a, b, c };
    for (NSUInteger i = 0; i < 3; i++) {
        CGPoint vertex = vertices[i];
        CGPoint previous = vertices[(i + 2) % 3];
        CGPoint next = vertices[(i + 1) % 3];
        CGFloat previousLength = hypot(previous.x - vertex.x, previous.y - vertex.y);
        CGFloat nextLength = hypot(next.x - vertex.x, next.y - vertex.y);
        CGPoint before = CGPointMake(vertex.x + (previous.x - vertex.x) * radius / previousLength,
                                     vertex.y + (previous.y - vertex.y) * radius / previousLength);
        CGPoint after = CGPointMake(vertex.x + (next.x - vertex.x) * radius / nextLength,
                                    vertex.y + (next.y - vertex.y) * radius / nextLength);
        if (i == 0) [path moveToPoint:before];
        else [path addLineToPoint:before];
        [path addQuadCurveToPoint:after controlPoint:vertex];
    }
    [path closePath];
}

static void GLDrawIcon(GLIcon icon) {
    UIBezierPath *path = [UIBezierPath bezierPath];
    switch (icon) {
        case GLIconPlay:
            path.lineJoinStyle = kCGLineJoinRound;
            [path moveToPoint:CGPointMake(7, 3)];
            [path addQuadCurveToPoint:CGPointMake(21, 10) controlPoint:CGPointMake(23, 11)];
            [path addQuadCurveToPoint:CGPointMake(21, 14) controlPoint:CGPointMake(23, 13)];
            [path addLineToPoint:CGPointMake(7, 21)];
            [path addQuadCurveToPoint:CGPointMake(4, 19) controlPoint:CGPointMake(5, 22)];
            [path addLineToPoint:CGPointMake(4, 5)];
            [path addQuadCurveToPoint:CGPointMake(7, 3) controlPoint:CGPointMake(4, 2)];
            [path closePath];
            [path fill];
            return;
        case GLIconPause:
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(5, 3, 5.5, 18) cornerRadius:2] fill];
            [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(13.5, 3, 5.5, 18) cornerRadius:2] fill];
            return;
        case GLIconNext:
        case GLIconPrevious: {
            BOOL next = icon == GLIconNext;
            CGFloat direction = next ? 1 : -1;
            CGFloat x = next ? 2 : 22;
            GLAppendRoundedTriangle(path, CGPointMake(x, 4), CGPointMake(x + direction * 9, 12),
                                    CGPointMake(x, 20), 1.6);
            x += direction * 10;
            GLAppendRoundedTriangle(path, CGPointMake(x, 4), CGPointMake(x + direction * 9, 12),
                                    CGPointMake(x, 20), 1.6);
            [path fill];
            return;
        }
        case GLIconShuffle:
            path.lineWidth = 2;
            [path moveToPoint:CGPointMake(2, 7)];
            [path addLineToPoint:CGPointMake(7, 7)];
            [path addCurveToPoint:CGPointMake(17, 17) controlPoint1:CGPointMake(12, 7) controlPoint2:CGPointMake(12, 17)];
            [path addLineToPoint:CGPointMake(20, 17)];
            [path moveToPoint:CGPointMake(2, 17)];
            [path addLineToPoint:CGPointMake(7, 17)];
            [path addCurveToPoint:CGPointMake(17, 7) controlPoint1:CGPointMake(12, 17) controlPoint2:CGPointMake(12, 7)];
            [path addLineToPoint:CGPointMake(20, 7)];
            [path stroke];
            for (NSNumber *y in @[ @7, @17 ]) {
                UIBezierPath *head = [UIBezierPath bezierPath];
                [head moveToPoint:CGPointMake(19, y.floatValue - 3.5)];
                [head addLineToPoint:CGPointMake(23, y.floatValue)];
                [head addLineToPoint:CGPointMake(19, y.floatValue + 3.5)];
                [head closePath];
                [head fill];
            }
            return;
        case GLIconRepeat:
        case GLIconRepeatOne: {
            path = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(3, 6, 18, 12) cornerRadius:4];
            path.lineWidth = 2;
            [path stroke];
            UIBezierPath *head = [UIBezierPath bezierPath];
            [head moveToPoint:CGPointMake(13, 2.5)];
            [head addLineToPoint:CGPointMake(17.5, 6)];
            [head addLineToPoint:CGPointMake(13, 9.5)];
            [head closePath];
            [head fill];
            if (icon == GLIconRepeatOne) {
                [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(15, 13, 9, 9)] fill];
            }
            return;
        }
        case GLIconQueue:
            for (int i = 0; i < 3; i++) [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(3, 5 + i * 6, 18, 2.2) cornerRadius:1.1] fill];
            return;
        case GLIconTimer: {
            // A moon: a circle with a circle cut out.
            UIBezierPath *moon = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(3, 3, 18, 18)];
            [moon appendPath:[UIBezierPath bezierPathWithOvalInRect:CGRectMake(9, 0, 16, 16)]];
            moon.usesEvenOddFillRule = YES;
            [moon addClip];
            [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(3, 3, 18, 18)] fill];
            return;
        }
        case GLIconClose:
            path.lineWidth = 2.6;
            path.lineCapStyle = kCGLineCapRound;
            path.lineJoinStyle = kCGLineJoinRound;
            [path moveToPoint:CGPointMake(4, 9)];
            [path addLineToPoint:CGPointMake(12, 16)];
            [path addLineToPoint:CGPointMake(20, 9)];
            [path stroke];
            return;
        case GLIconMore:
            for (int x = 4; x <= 18; x += 7) {
                [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(x, 10, 4, 4)] fill];
            }
            return;
        case GLIconHeart: {
            [path moveToPoint:CGPointMake(12, 21)];
            [path addCurveToPoint:CGPointMake(3, 11) controlPoint1:CGPointMake(3, 14) controlPoint2:CGPointMake(3, 11)];
            [path addCurveToPoint:CGPointMake(7, 4) controlPoint1:CGPointMake(3, 7) controlPoint2:CGPointMake(4, 4)];
            [path addCurveToPoint:CGPointMake(12, 8) controlPoint1:CGPointMake(10, 4) controlPoint2:CGPointMake(12, 6)];
            [path addCurveToPoint:CGPointMake(17, 4) controlPoint1:CGPointMake(12, 6) controlPoint2:CGPointMake(14, 4)];
            [path addCurveToPoint:CGPointMake(21, 11) controlPoint1:CGPointMake(20, 4) controlPoint2:CGPointMake(21, 7)];
            [path addCurveToPoint:CGPointMake(12, 21) controlPoint1:CGPointMake(21, 11) controlPoint2:CGPointMake(21, 14)];
            [path closePath];
            [path fill];
            return;
        }
        case GLIconSeekBack:
        case GLIconSeekForward: {
            BOOL forward = icon == GLIconSeekForward;
            CGFloat first = forward ? 2 : 22;
            CGFloat direction = forward ? 1 : -1;
            CGFloat x = first;
            GLAppendRoundedTriangle(path, CGPointMake(x, 4), CGPointMake(x + direction * 9, 12),
                                    CGPointMake(x, 20), 1.6);
            x += direction * 10;
            GLAppendRoundedTriangle(path, CGPointMake(x, 4), CGPointMake(x + direction * 9, 12),
                                    CGPointMake(x, 20), 1.6);
            [path fill];
            return;
        }
    }
}

UIImage *GLIconImage(GLIcon icon, CGFloat size, UIColor *color) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(size, size), NO, 0);
    CGContextRef context = UIGraphicsGetCurrentContext();
    CGContextScaleCTM(context, size / 24, size / 24);
    [color setFill];
    [color setStroke];
    GLDrawIcon(icon);
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

UIImage *GLThumbImage(CGFloat diameter, UIColor *color) {
    return GLThumbImageWithOffset(diameter, color, 0);
}

UIImage *GLThumbImageWithOffset(CGFloat diameter, UIColor *color, CGFloat dy) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(diameter + 8, diameter + 8), NO, 0);
    [color setFill];
    [[UIBezierPath bezierPathWithOvalInRect:CGRectMake(4, 4 + dy, diameter, diameter)] fill];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return image;
}

UIImage *GLBarImage(UIColor *color) {
    UIGraphicsBeginImageContextWithOptions(CGSizeMake(5, 3), NO, 0);
    [color setFill];
    [[UIBezierPath bezierPathWithRoundedRect:CGRectMake(0, 0, 5, 3) cornerRadius:1.5] fill];
    UIImage *image = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return [image resizableImageWithCapInsets:UIEdgeInsetsMake(0, 2, 0, 2)];
}
