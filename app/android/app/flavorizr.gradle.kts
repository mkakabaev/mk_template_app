import com.android.build.gradle.AppExtension

val android = project.extensions.getByType(AppExtension::class.java)

android.apply {
    flavorDimensions("flavor-type")

    productFlavors {
        create("dev") {
            dimension = "flavor-type"
            applicationId = "com.kakabaev.mk_template_app.dev"
            resValue(type = "string", name = "app_name", value = "MK Template App Dev")
        }
        create("stage") {
            dimension = "flavor-type"
            applicationId = "com.kakabaev.mk_template_app.stage"
            resValue(type = "string", name = "app_name", value = "MK Template App Stage")
        }
        create("prod") {
            dimension = "flavor-type"
            applicationId = "com.kakabaev.mk_template_app"
            resValue(type = "string", name = "app_name", value = "MK Template App")
        }
    }
}