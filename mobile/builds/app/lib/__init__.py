#!/usr/bin/env python3
# -*- coding: utf-8 -*-

from enum import Enum
from mimetypes import init
from typing import Optional, Dict, Tuple
import mk.devtools.firebase as firebase
import mk.devtools.flutter as flutter
import mk.tools.dmg as dmg
from mk.core import (
    Console,
    ConsoleStyle,
    Path,
    Directory,
    File,
    DateTime,
    DateTimeFormat,
    success,
    Script,
)

lib_path = Path(Path(__file__).parent)
project_path = lib_path + "../../../app"
build_path = lib_path + "../builds"
release_notes_dir_path = lib_path + "../release_notes"
log_dir = None

class DistributionDestination(Enum):
    ADMIN = 1
    TESTERS = 2


class Flavor(Enum):
    DEV = 1
    STAGE = 2
    PROD = 3

    @property
    def flutter_tag(self):
        return self.name.lower()


class BuildConfig:
    def __init__(
        self,
        name: str,
        flavor: Flavor,
        fb_testing_group: str,
        fb_app_id: str,
    ):
        self.name = name
        self.flavor = flavor
        self.fb_testing_group = fb_testing_group
        self.fb_app_id = fb_app_id
        self.admin_emails = ["murad.kakabayev@gmail.com", "mk221dev@gmail.com"]
        self.environment: dict[str, str] = {}
        self.main_module = "lib/main.dart"


class AndroidBuildConfig(BuildConfig):
    def __init__(
        self,
        flavor: Flavor,
        fb_testing_group: str,
        fb_app_id: str,
    ):
        super().__init__(
            name=f"ANDROID-{flavor.name}",
            flavor=flavor,
            fb_testing_group=fb_testing_group,
            fb_app_id=fb_app_id,
        )


class IOSBuildConfig(BuildConfig):
    def __init__(
        self,
        flavor: Flavor,
        fb_testing_group: str,
        fb_app_id: str,
    ):
        super().__init__(
            name=f"IOS-{flavor.name}",
            flavor=flavor,
            fb_testing_group=fb_testing_group,
            fb_app_id=fb_app_id,
        )


fb_android_internal_testing_group = "android:-internal-testing"
fb_ios_internal_testing_group = "ios:-internal-testing"

android_configs = [
    AndroidBuildConfig(
        Flavor.DEV,
        fb_testing_group=fb_android_internal_testing_group,
        fb_app_id="1:XXX:android:YYYY",
    ),
    AndroidBuildConfig(
        Flavor.STAGE,
        fb_testing_group=fb_android_internal_testing_group,
        fb_app_id="1:XXX:android:YYYY",
    ),
    AndroidBuildConfig(
        Flavor.PROD,
        fb_testing_group=fb_android_internal_testing_group,
        fb_app_id="1:XXX:android:YYYY",
    ),
]


ios_configs = [
    IOSBuildConfig(
        Flavor.DEV,
        fb_testing_group=fb_ios_internal_testing_group,
        fb_app_id="1:XXX:ios:YYYY",
    ),
    IOSBuildConfig(
        Flavor.STAGE,
        fb_testing_group=fb_ios_internal_testing_group,
        fb_app_id="1:XXX:ios:YYYY",
    ),
    IOSBuildConfig(
        Flavor.PROD,
        fb_testing_group=fb_ios_internal_testing_group,
        fb_app_id="1:XXX:ios:YYYY",
    ),
]


def get_android_config(flavor: Flavor) -> AndroidBuildConfig:
    for config in android_configs:
        if config.flavor == flavor:
            return config
    raise Exception(f"Android config for {flavor} not found")


def get_ios_config(flavor: Flavor) -> IOSBuildConfig:
    for config in ios_configs:
        if config.flavor == flavor:
            return config
    raise Exception(f"iOS config for {flavor} not found")

def get_firebase_token() -> str:
    p = Path(lib_path + "../../../other/secrets/firebase/distribution_token.txt")
    f = File(p)
    text = f.read_all().strip()
    return text

get_firebase_token()

class Builder:
    log_dir = None

    def __init__(self):
        self.log_dir = None
        self.flutter_project = flutter.Project(project_path)

    def _load_release_notes(self):
        self.release_notes_file = (
            release_notes_dir_path + f"{self.flutter_project.version_xyz}.txt"
        )
        self.release_notes_file.ensure_exists()

    def _get_output_dir(self, child=None):
        return Path([build_path, self.flutter_project.version_xyz, child])

    def _set_logging(self, name, force=False):
        if force or self.log_dir is None:
            log_dir = Directory(self._get_output_dir("logs"), must_exist=True)
            Console.set_log_file(
                log_dir.path
                + f"{DateTime().format(DateTimeFormat.LOG_FILE_NAME)}_{name}.log"
            )
            self.log_dir = log_dir

    def _create_and_set_distribution_info(self, file: File | None, config: BuildConfig):
        """
        Created and set distribution info to Script's clipboard. It will be used later to upload to Firebase.
        Typically called internally by build functions.
        """
        if file is None:
            raise Exception("Distribution file is not found")

        info = DistributionInfo(
            title=f"Distribute {config.name}",
            file=file,
            app_id=config.fb_app_id,
            internal_testing_group=config.fb_testing_group,
            release_notes_file=self.release_notes_file,
            my_emails=config.admin_emails,
        )

        append_distribution_info(info)

        # Print it to console, just to be able restore it in logs, if needed
        Console.write(info)

    def build_android_apk(self, config: AndroidBuildConfig):
        self._load_release_notes()
        flavor = config.flavor.flutter_tag
        self._set_logging(f"build_apk_{flavor}")
        result = flutter.Flutter().build_apk(
            project=self.flutter_project,
            flavor=flavor,
            main_module=config.main_module,
            output_dir=self._get_output_dir(f"{flavor}/android"),
            environment=config.environment,
        )
        self._create_and_set_distribution_info(result.apk_file, config)
        success(f"APK is built for {config.name} config")

    def build_android_bundle(self, config: AndroidBuildConfig):
        self._load_release_notes()
        flavor = config.flavor.flutter_tag
        self._set_logging(f"build_aab_{flavor}")
        flutter.Flutter().build_app_bundle(
            project=self.flutter_project,
            flavor=flavor,
            main_module=config.main_module,
            output_dir=self._get_output_dir(f"{flavor}/android"),
            environment=config.environment,
        )
        success(f"App bundle is built for {config.name} config")

    def build_ios_adhoc(self, config: IOSBuildConfig):
        self._load_release_notes()
        flavor = config.flavor.flutter_tag
        self._set_logging(f"build_ios_adhoc_{flavor}")
        result = flutter.Flutter().build_ios(
            project=self.flutter_project,
            flavor=flavor,
            main_module=config.main_module,
            archive_dir=self._get_output_dir(f"{flavor}/ios"),
            ad_hoc_export=True,
            analyze_size=False,  # does not work actually. Investigate!
            environment=config.environment,
        )
        self._create_and_set_distribution_info(result.ad_hoc_ipa_file, config)
        success(f"iOS AdHoc is built for {config.name} config")
        return result

    def build_ios_app_store(self, config: IOSBuildConfig):
        flavor = config.flavor.flutter_tag
        self._set_logging(f"build_ios_app_store_{flavor}")
        flutter.Flutter().build_ios(
            project=self.flutter_project,
            flavor=flavor,
            main_module=config.main_module,
            archive_dir=self._get_output_dir(f"{flavor}/ios"),
            app_store_export=True,
            app_store_upload=True,
            environment=config.environment,
        )
        success(f"iOS APP STORE is built and uploaded for {config.name} config")

    def upload_all_to_firebase(self, destination: DistributionDestination):
        """
        Having list of DistributionInfo in clipboard, upload them to Firebase.
        DistributionInfo is typically added by append_distribution_info function.
        Some building functions add it automatically. (build_apk, build_ios_ad_hoc, etc.)
        """

        self._set_logging("distribution")

        d_infos = Script.clipboard.get_list("distribution")[:]
        Script.clipboard.remove("distribution")
        if len(d_infos) == 0:
            raise Exception("There is no DistributionInfo records in the Script.clipboard")
        for d_info in d_infos:
            Console.write(f"WILL UPLOAD {d_info.path}")

        for d_info in d_infos:
            tester_groups = None
            tester_emails = None
            if destination == DistributionDestination.ADMIN:
                tester_emails = d_info.my_emails
            elif destination == DistributionDestination.TESTERS:
                tester_groups = [d_info.internal_testing_group]
            else:
                raise Exception(f"Unknown destination: {destination}")

            fb = firebase.Firebase(token=get_firebase_token())
            fb.app_distribution_upload(
                path=d_info.path,
                title=d_info.title,
                app_id=d_info.app_id,
                display_output=True,
                tester_groups=tester_groups,
                tester_emails=tester_emails,
                release_notes_file=d_info.release_notes_file,
            )
            success(f"{d_info.path} is uploaded to Firebase")


# def run_subscript(subscript: str, set_logging: bool = True):
#     if set_logging:
#         log_name = subscript.replace("/", "_")
#         if log_name.endswith(".py"):
#             log_name = log_name[:-3]
#         # a way to pass log_name between different configs
#         Script.clipboard["log_name"] = log_name
#         # this adds "-- ENTERING -- to new logs"
#         _set_logging(log_name, force=True)
#     Script.run_subscript(subscript)

class DistributionInfo:
    """
    Information about distribution file.
    During the building we collect it in clipboard and then use it to upload to Firebase.
    This is a way to save/resume the process while debugging or fixing the uploading process.
    """

    def __init__(
        self,
        file: File,
        app_id: str,
        release_notes_file: Path,
        title: str,
        my_emails: list[str],
        internal_testing_group: str,
    ):
        if file is None:
            raise Exception("Distribution file is not found")
        file.path.ensure_exists()
        self.path = file.path
        self.app_id = app_id
        self.internal_testing_group = internal_testing_group
        self.release_notes_file = release_notes_file
        self.title = title
        self.my_emails = my_emails
        self.internal_group = internal_testing_group

    def __repr__(self) -> str:
        return f"""
DistributionInfo(
    title='{self.title}',
    file=File('{self.path.fspath}'),
    app_id='{self.app_id}',
    release_notes_file=Path('{self.release_notes_file.fspath}'),
    my_emails={self.my_emails},
    internal_testing_group='{self.internal_testing_group}'
)
"""


def append_distribution_info(info: DistributionInfo):
    Script.clipboard.append_to_list("distribution", info)


