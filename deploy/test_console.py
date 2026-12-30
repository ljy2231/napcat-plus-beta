"""Exercise the Beta menu without reading any real host state."""
import io
import runpy
import unittest
from contextlib import redirect_stdout
from pathlib import Path
from unittest.mock import patch

cli = runpy.run_path(str(Path(__file__).with_name('napcat-plus')))


class ConsoleTests(unittest.TestCase):
    def test_port_change_preserves_proxy_origin_and_image(self):
        for origin, expected in [('https://beta.example', 'https://beta.example'),
                                 ('http://[2001:db8::40]:6100', 'http://[2001:db8::40]:7500'),
                                 ('http://10.0.0.40:6100', 'http://10.0.0.40:7500')]:
            service = {'container_name': 'napcat-plus-beta', 'image': 'fixed',
                       'environment': {'NAPCAT_DOCKER_UPDATER_ORIGIN': origin},
                       'ports': ['0.0.0.0:6100:6099/tcp']}
            cli['change_port'](service, 7500)
            self.assertEqual(service['ports'], ['0.0.0.0:7500:6099/tcp', '[::]:7500:6099/tcp'])
            self.assertEqual(service['environment']['NAPCAT_DOCKER_UPDATER_ORIGIN'], expected)
            self.assertEqual(service['image'], 'fixed')

    def test_never_broaden_restricted_or_non_beta(self):
        for name, bind in [('napcat-plus', '0.0.0.0'), ('napcat-plus-beta', '127.0.0.1')]:
            with self.assertRaises(ValueError):
                cli['change_port']({'container_name': name, 'ports': [f'{bind}:6100:6099/tcp']}, 7800)

    def test_menu_targets_verified_container_and_requires_confirmation(self):
        calls = []
        def fake(*args): calls.append(args)
        with patch.dict(cli['main'].__globals__, {'inspect_beta': lambda: {'Id': 'beta-id'}, 'docker': fake}), \
                patch('builtins.input', side_effect=['3', '4', 'n', '5', 'y', '2', '0']), \
                redirect_stdout(io.StringIO()) as out:
            cli['main']()
        self.assertIn('napcat-plus控制台', out.getvalue())
        self.assertEqual(calls, [('start', 'beta-id'), ('restart', 'beta-id'), ('logs', '--tail', '80', 'beta-id')])


if __name__ == '__main__':
    unittest.main()
