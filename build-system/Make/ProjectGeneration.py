import json
import os
import shutil

from BuildEnvironment import is_apple_silicon, call_executable, BuildEnvironment


def remove_directory(path):
    if os.path.isdir(path):
        shutil.rmtree(path)

def generate_xcodeproj(build_environment: BuildEnvironment, disable_extensions, disable_provisioning_profiles, include_release, generate_dsym, bazel_app_arguments, target_name):
    # The product target is Zovgram in the Telegram package. Accept the historical
    # `Telegram/Telegram` form and canonical Bazel labels for compatibility.
    normalized_target = target_name.removeprefix('//')
    if ':' in normalized_target:
        package, target = normalized_target.split(':', 1)
    elif '/' in normalized_target:
        package, target = normalized_target.split('/', 1)
    else:
        package, target = 'Telegram', normalized_target
    # Accept both historical application and generated-project aliases. The
    # xcodeproj target is derived from the canonical application target below,
    # so an explicit `Telegram_xcodeproj` must not become a doubled suffix.
    if target.endswith('_xcodeproj'):
        target = target[:-len('_xcodeproj')]
    if package == 'Telegram' and target == 'Telegram':
        target = 'Zovgram'

    bazel_generate_arguments = [build_environment.bazel_path]

    bazel_generate_arguments += ['run', '//{}:{}_xcodeproj'.format(package, target)]

    if target == 'Zovgram':
        if disable_extensions:
            bazel_generate_arguments += ['--//{}:disableExtensions'.format(package)]
        bazel_generate_arguments += ['--//{}:disableStripping'.format(package)]

    project_bazel_arguments = []
    for argument in bazel_app_arguments:
        project_bazel_arguments.append(argument)

    if target == 'Zovgram':
        if disable_extensions:
            project_bazel_arguments += ['--//{}:disableExtensions'.format(package)]
        project_bazel_arguments += ['--//{}:disableStripping'.format(package)]

    project_bazel_arguments += ['--features=-swift.debug_prefix_map']
    project_bazel_arguments += ['--features=swift.emit_swiftsourceinfo']
    
    xcodeproj_bazelrc = os.path.join(build_environment.base_path, 'xcodeproj.bazelrc')
    if os.path.isfile(xcodeproj_bazelrc):
        os.unlink(xcodeproj_bazelrc)
    with open(xcodeproj_bazelrc, 'w') as file:
        for argument in project_bazel_arguments:
            file.write('build ' + argument + '\n')

    call_executable(bazel_generate_arguments)

    xcodeproj_path = '{}.xcodeproj'.format('{}:{}'.format(package, target).replace(':', '/'))
    return xcodeproj_path


def generate(build_environment: BuildEnvironment, disable_extensions, disable_provisioning_profiles, include_release, generate_dsym, bazel_app_arguments, target_name) -> str:
    return generate_xcodeproj(build_environment, disable_extensions, disable_provisioning_profiles, include_release, generate_dsym, bazel_app_arguments, target_name)
