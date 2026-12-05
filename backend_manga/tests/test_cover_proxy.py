import unittest
from unittest.mock import Mock, patch

import requests

from manga_api import create_app


class MangaCoverProxyTests(unittest.TestCase):
    def setUp(self):
        self.app = create_app()
        self.app.config['TESTING'] = False
        self.client = self.app.test_client()

    def assert_stream_error_response(self, error, expected_status):
        upstream = Mock()
        upstream.status_code = 200
        upstream.headers = {'Content-Type': 'image/jpeg'}
        upstream.iter_content.side_effect = error

        with patch('manga_api.routes.requests.get', return_value=upstream):
            response = self.client.get(
                '/api/cover/32d76d19-8a05-4db0-9fc2-e0b0648fe9d0/cover.jpg'
            )

        self.assertEqual(response.status_code, expected_status)
        upstream.close.assert_called_once()

    def test_stream_timeout_returns_gateway_timeout(self):
        self.assert_stream_error_response(
            requests.exceptions.ReadTimeout('upstream read timed out'),
            504,
        )

    def test_stream_connection_error_returns_bad_gateway(self):
        self.assert_stream_error_response(
            requests.exceptions.ConnectionError('upstream connection closed'),
            502,
        )


if __name__ == '__main__':
    unittest.main()
