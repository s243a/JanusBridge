#!/usr/bin/env python3
"""
hidden_socket_rpyc.py - RPyC server with hidden socket binding for SSH tunneling

This creates an RPyC server that binds to a random local port or abstract
socket, making it invisible to external network scans and only accessible
through SSH tunneling.
"""

import rpyc
from rpyc.utils.server import ThreadedServer
from rpyc.core.service import ClassicService
import socket
import sys
import os
import platform
import tempfile
import atexit

class HiddenSocketServer:
    """RPyC server that binds to hidden or random sockets for security."""
    
    def __init__(self, service_class=ClassicService):
        self.service_class = service_class
        self.server = None
        self.socket_info = None
        self.socket_type = None
        self.cleanup_file = None
    
    def start_abstract_socket(self, socket_name):
        """
        Start server on Linux abstract namespace socket (memory only).
        
        Abstract sockets start with \0 and don't appear in the filesystem.
        They're perfect for hiding services that should only be accessible
        via SSH tunnel.
        """
        if platform.system() != 'Linux':
            raise OSError("Abstract namespace sockets only work on Linux")
        
        # Create abstract namespace socket
        sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        abstract_name = f'\0{socket_name}'
        sock.bind(abstract_name)
        sock.listen(5)
        
        print(f"RPyC server bound to abstract socket: {socket_name}")
        print("This socket is only visible in memory, not on filesystem")
        print(f"Connect via SSH tunnel: ssh -L 18812:@{socket_name} user@host")
        
        self.socket_info = abstract_name
        self.socket_type = 'abstract'
        
        # Create RPyC server with existing socket
        self.server = ThreadedServer(
            self.service_class,
            socket=sock,
            protocol_config={"allow_all_attrs": True}
        )
        
        self.server.start()
    
    def start_random_loopback(self):
        """
        Start server on random loopback port.
        
        The OS assigns an unused port, making it hard to discover
        without knowing the specific port number.
        """
        # Create socket bound to random port
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        sock.bind(('127.0.0.1', 0))  # 0 = let OS choose port
        sock.listen(5)
        
        host, port = sock.getsockname()
        print(f"RPyC server bound to random port: {host}:{port}")
        print("This port is only accessible from localhost")
        print(f"Connect via SSH tunnel: ssh -L 18812:localhost:{port} user@host")
        
        # Save port info to file for SSH script
        self._save_port_info(port)
        
        self.socket_info = (host, port)
        self.socket_type = 'random_port'
        
        # Create RPyC server with existing socket
        self.server = ThreadedServer(
            self.service_class,
            socket=sock,
            protocol_config={"allow_all_attrs": True}
        )
        
        self.server.start()
    
    def start_unix_socket(self, socket_path=None):
        """
        Start server on Unix domain socket (filesystem-based).
        
        More portable than abstract sockets but visible in filesystem.
        """
        if platform.system() == 'Windows':
            raise OSError("Unix domain sockets not supported on Windows")
        
        if socket_path is None:
            # Create temporary socket file
            socket_dir = tempfile.mkdtemp(prefix='rpyc_hidden_')
            socket_path = os.path.join(socket_dir, 'rpyc.sock')
            self.cleanup_file = socket_dir
            atexit.register(self._cleanup_socket)
        
        # Create Unix socket
        sock = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        
        # Remove existing socket file if present
        try:
            os.unlink(socket_path)
        except OSError:
            pass
        
        sock.bind(socket_path)
        sock.listen(5)
        
        # Restrict permissions (owner only)
        os.chmod(socket_path, 0o600)
        
        print(f"RPyC server bound to Unix socket: {socket_path}")
        print("Socket file permissions: 600 (owner only)")
        print(f"Connect via SSH tunnel: ssh -L 18812:{socket_path} user@host")
        
        self.socket_info = socket_path
        self.socket_type = 'unix'
        
        # Create RPyC server with existing socket
        self.server = ThreadedServer(
            self.service_class,
            socket=sock,
            protocol_config={"allow_all_attrs": True}
        )
        
        self.server.start()
    
    def _save_port_info(self, port):
        """Save port info for SSH tunnel setup."""
        info_file = os.path.expanduser('~/.rpyc_hidden_port')
        with open(info_file, 'w') as f:
            f.write(f"{port}\n")
            f.write(f"# SSH tunnel command:\n")
            f.write(f"# ssh -L 18812:localhost:{port} user@remote-host\n")
        os.chmod(info_file, 0o600)
        print(f"Port info saved to: {info_file}")
    
    def _cleanup_socket(self):
        """Clean up Unix socket file."""
        if self.cleanup_file and os.path.exists(self.cleanup_file):
            import shutil
            shutil.rmtree(self.cleanup_file)
    
    def get_connection_info(self):
        """Get information needed to connect to the hidden server."""
        return {
            'type': self.socket_type,
            'info': self.socket_info,
            'ssh_tunnel_examples': self._get_ssh_examples()
        }
    
    def _get_ssh_examples(self):
        """Generate SSH tunnel examples based on socket type."""
        examples = []
        
        if self.socket_type == 'abstract':
            socket_name = self.socket_info[1:]  # Remove \0
            examples.append(f"ssh -L 18812:@{socket_name} user@host")
            
        elif self.socket_type == 'random_port':
            _, port = self.socket_info
            examples.append(f"ssh -L 18812:localhost:{port} user@host")
            examples.append(f"ssh -L 0.0.0.0:18812:localhost:{port} user@host  # Allow external")
            
        elif self.socket_type == 'unix':
            examples.append(f"ssh -L 18812:{self.socket_info} user@host")
        
        return examples


def generate_ssh_tunnel_script(server_info, output_file='connect_hidden_rpyc.sh'):
    """Generate SSH tunnel connection script."""
    
    script_content = f"""#!/bin/bash
# SSH Tunnel Script for Hidden RPyC Server
# Generated automatically - do not edit

# Server information
SOCKET_TYPE="{server_info['type']}"
"""
    
    if server_info['type'] == 'random_port':
        _, port = server_info['info']
        script_content += f"""
REMOTE_PORT={port}
LOCAL_PORT=${{1:-18812}}
REMOTE_HOST=${{2:-localhost}}
SSH_USER=${{3:-$USER}}

echo "Creating SSH tunnel to hidden RPyC server..."
echo "Local port: $LOCAL_PORT -> Remote: localhost:$REMOTE_PORT"

ssh -N -L $LOCAL_PORT:localhost:$REMOTE_PORT $SSH_USER@$REMOTE_HOST
"""
    
    elif server_info['type'] == 'abstract':
        socket_name = server_info['info'][1:]
        script_content += f"""
SOCKET_NAME="{socket_name}"
LOCAL_PORT=${{1:-18812}}
REMOTE_HOST=${{2:-localhost}}
SSH_USER=${{3:-$USER}}

echo "Creating SSH tunnel to abstract socket..."
echo "Local port: $LOCAL_PORT -> Abstract socket: @$SOCKET_NAME"

ssh -N -L $LOCAL_PORT:@$SOCKET_NAME $SSH_USER@$REMOTE_HOST
"""
    
    elif server_info['type'] == 'unix':
        script_content += f"""
SOCKET_PATH="{server_info['info']}"
LOCAL_PORT=${{1:-18812}}
REMOTE_HOST=${{2:-localhost}}
SSH_USER=${{3:-$USER}}

echo "Creating SSH tunnel to Unix socket..."
echo "Local port: $LOCAL_PORT -> Unix socket: $SOCKET_PATH"

ssh -N -L $LOCAL_PORT:$SOCKET_PATH $SSH_USER@$REMOTE_HOST
"""
    
    with open(output_file, 'w') as f:
        f.write(script_content)
    
    os.chmod(output_file, 0o755)
    print(f"SSH tunnel script generated: {output_file}")
    print(f"Usage: ./{output_file} [local_port] [remote_host] [ssh_user]")


# Secure service loader for production use
def start_secure_hidden_server(socket_type='random', service='classic'):
    """
    Start a hidden RPyC server with specified socket type and service.
    
    Args:
        socket_type: 'random', 'abstract', or 'unix'
        service: 'classic' or 'custom'
    """
    
    # Choose service class
    if service == 'classic':
        from rpyc.core.service import ClassicService
        service_class = ClassicService
    else:
        # Import custom service if available
        try:
            from custom_rpyc_service import JanusBridgeService
            service_class = JanusBridgeService
        except ImportError:
            print("Custom service not found, using ClassicService")
            service_class = ClassicService
    
    server = HiddenSocketServer(service_class)
    
    try:
        if socket_type == 'abstract' and platform.system() == 'Linux':
            server.start_abstract_socket('janus_rpyc_hidden')
        elif socket_type == 'unix' and platform.system() != 'Windows':
            server.start_unix_socket()
        else:
            # Default to random port (works everywhere)
            server.start_random_loopback()
        
        # Generate connection script
        info = server.get_connection_info()
        generate_ssh_tunnel_script(info)
        
    except KeyboardInterrupt:
        print("\nShutting down hidden server...")


if __name__ == '__main__':
    import argparse
    
    parser = argparse.ArgumentParser(description='Hidden Socket RPyC Server')
    parser.add_argument('--socket-type', choices=['random', 'abstract', 'unix'],
                       default='random', help='Socket binding type')
    parser.add_argument('--service', choices=['classic', 'custom'],
                       default='classic', help='Service type to run')
    
    args = parser.parse_args()
    
    start_secure_hidden_server(args.socket_type, args.service)