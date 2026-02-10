package com.llyina.oj.common.swagger.annotation;

import org.springframework.context.annotation.Import;
import com.llyina.oj.common.swagger.config.SwaggerConfig;
import java.lang.annotation.*;

@Target(ElementType.TYPE)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@Import(SwaggerConfig.class)
public @interface EnableSwaggerDoc {
}
