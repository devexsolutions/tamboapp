#!/usr/bin/env python3
"""
Script para extraer y convertir datos de chat de Trae a formato JSON
"""

import sqlite3
import json
import os
import sys
from pathlib import Path
import argparse
from datetime import datetime

def extract_chat_data_from_vscdb(vscdb_path):
    """Extrae datos de chat de un archivo .vscdb"""
    try:
        conn = sqlite3.connect(vscdb_path)
        cursor = conn.cursor()
        
        # Obtener todas las claves que podrían contener datos de chat
        cursor.execute("SELECT key, value FROM ItemTable WHERE key LIKE '%chat%' OR key LIKE '%memento%' OR key LIKE '%conversation%'")
        rows = cursor.fetchall()
        
        chat_data = []
        
        for key, value_blob in rows:
            try:
                # Intentar decodificar como UTF-8
                value_str = value_blob.decode('utf-8')
                
                # Intentar parsear como JSON
                try:
                    data = json.loads(value_str)
                    chat_data.append({
                        'key': key,
                        'data': data,
                        'type': 'json'
                    })
                except json.JSONDecodeError:
                    # Si no es JSON válido, guardarlo como texto
                    if len(value_str) > 20:  # Solo si tiene contenido significativo
                        chat_data.append({
                            'key': key,
                            'data': value_str,
                            'type': 'text'
                        })
            except UnicodeDecodeError:
                # Si no se puede decodificar, intentar con otros encodings
                try:
                    value_str = value_blob.decode('latin-1')
                    if len(value_str) > 20:
                        chat_data.append({
                            'key': key,
                            'data': value_str,
                            'type': 'binary_text'
                        })
                except:
                    continue
        
        conn.close()
        return chat_data
        
    except Exception as e:
        print(f"Error procesando {vscdb_path}: {e}")
        return []

def process_trae_directory(trae_dir):
    """Procesa todo el directorio de datos de Trae"""
    user_chat_data_dir = Path(trae_dir) / "user_chat_data"
    
    if not user_chat_data_dir.exists():
        print(f"Error: No se encontró el directorio user_chat_data en {trae_dir}")
        return None
    
    all_chats = []
    
    for chat_dir in user_chat_data_dir.iterdir():
        if chat_dir.is_dir():
            vscdb_file = chat_dir / "data.vscdb"
            if vscdb_file.exists():
                print(f"Procesando: {chat_dir.name}")
                chat_data = extract_chat_data_from_vscdb(str(vscdb_file))
                
                if chat_data:
                    # Buscar imágenes asociadas
                    images_dir = chat_dir / "images"
                    images = []
                    if images_dir.exists():
                        for img_file in images_dir.iterdir():
                            if img_file.is_file():
                                images.append(str(img_file.relative_to(Path(trae_dir))))
                    
                    all_chats.append({
                        'chat_id': chat_dir.name,
                        'data': chat_data,
                        'images': images,
                        'processed_at': datetime.now().isoformat()
                    })
    
    return {
        'extracted_at': datetime.now().isoformat(),
        'source_directory': str(trae_dir),
        'total_chats': len(all_chats),
        'chats': all_chats
    }

def convert_to_simple_format(extracted_data):
    """Convierte los datos extraídos a un formato más simple para importar"""
    simple_chats = []
    
    for chat in extracted_data['chats']:
        chat_messages = []
        
        for item in chat['data']:
            if item['type'] == 'json':
                # Intentar extraer mensajes del JSON
                messages = extract_messages_from_json(item['data'])
                chat_messages.extend(messages)
            elif item['type'] in ['text', 'binary_text']:
                # Tratar texto como un mensaje
                if len(item['data']) > 50:
                    chat_messages.append({
                        'content': item['data'][:1000],  # Limitar longitud
                        'timestamp': datetime.now().isoformat(),
                        'sender': 'user',
                        'source_key': item['key']
                    })
        
        if chat_messages:
            simple_chats.append({
                'chat_id': chat['chat_id'],
                'title': f"Chat importado de Trae - {chat['chat_id'][:8]}",
                'messages': chat_messages,
                'images': chat['images'],
                'created_at': datetime.now().isoformat()
            })
    
    return {
        'format_version': '1.0',
        'exported_from': 'trae',
        'exported_at': datetime.now().isoformat(),
        'total_chats': len(simple_chats),
        'chats': simple_chats
    }

def extract_messages_from_json(data):
    """Extrae mensajes de estructuras JSON variadas"""
    messages = []
    
    if isinstance(data, dict):
        # Buscar campos que podrían contener mensajes
        message_fields = ['messages', 'turns', 'conversations', 'entries', 'history', 'items']
        
        for field in message_fields:
            if field in data and isinstance(data[field], list):
                for item in data[field]:
                    message = extract_single_message(item)
                    if message:
                        messages.append(message)
        
        # Si no encontramos mensajes estructurados, crear uno con el contenido completo
        if not messages and len(str(data)) > 100:
            messages.append({
                'content': json.dumps(data, indent=2)[:1000],
                'timestamp': datetime.now().isoformat(),
                'sender': 'system',
                'source': 'json_dump'
            })
    
    elif isinstance(data, list):
        for item in data:
            message = extract_single_message(item)
            if message:
                messages.append(message)
    
    return messages

def extract_single_message(item):
    """Extrae un mensaje individual de un objeto"""
    if not isinstance(item, dict):
        return None
    
    # Buscar contenido
    content_fields = ['content', 'message', 'text', 'body', 'value', 'data']
    content = None
    
    for field in content_fields:
        if field in item and isinstance(item[field], str) and item[field].strip():
            content = item[field]
            break
    
    if not content:
        return None
    
    # Buscar timestamp
    timestamp_fields = ['timestamp', 'date', 'created_at', 'time', 'when']
    timestamp = datetime.now().isoformat()
    
    for field in timestamp_fields:
        if field in item:
            try:
                # Intentar parsear diferentes formatos de fecha
                if isinstance(item[field], (int, float)):
                    timestamp = datetime.fromtimestamp(item[field]).isoformat()
                elif isinstance(item[field], str):
                    timestamp = item[field]
                break
            except:
                continue
    
    # Determinar sender
    sender = 'user'
    if 'role' in item:
        sender = 'assistant' if item['role'] in ['assistant', 'ai', 'bot'] else 'user'
    elif 'sender' in item:
        sender = 'assistant' if item['sender'] in ['assistant', 'ai', 'bot'] else 'user'
    elif 'type' in item:
        sender = 'assistant' if item['type'] in ['assistant', 'ai', 'bot'] else 'user'
    
    return {
        'content': content,
        'timestamp': timestamp,
        'sender': sender,
        'metadata': {k: v for k, v in item.items() if k not in content_fields + timestamp_fields + ['role', 'sender', 'type']}
    }

def main():
    parser = argparse.ArgumentParser(description='Extraer datos de chat de Trae')
    parser.add_argument('input_dir', help='Directorio con los datos extraídos de Trae')
    parser.add_argument('-o', '--output', help='Archivo de salida JSON', default='trae_chats_extracted.json')
    parser.add_argument('--simple', action='store_true', help='Generar formato simplificado')
    
    args = parser.parse_args()
    
    if not os.path.exists(args.input_dir):
        print(f"Error: El directorio {args.input_dir} no existe")
        sys.exit(1)
    
    print(f"Extrayendo datos de: {args.input_dir}")
    extracted_data = process_trae_directory(args.input_dir)
    
    if not extracted_data:
        print("No se pudieron extraer datos")
        sys.exit(1)
    
    if args.simple:
        print("Convirtiendo a formato simplificado...")
        final_data = convert_to_simple_format(extracted_data)
    else:
        final_data = extracted_data
    
    print(f"Guardando en: {args.output}")
    with open(args.output, 'w', encoding='utf-8') as f:
        json.dump(final_data, f, indent=2, ensure_ascii=False)
    
    print(f"✅ Extracción completada:")
    print(f"   - Chats procesados: {final_data['total_chats']}")
    print(f"   - Archivo generado: {args.output}")

if __name__ == "__main__":
    main()