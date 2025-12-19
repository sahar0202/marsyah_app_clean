from kivy.app import App
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.textinput import TextInput
from kivy.uix.button import Button
import requests

class MarsyahUI(BoxLayout):
    def __init__(self, **kwargs):
        super().__init__(orientation='vertical', **kwargs)
        self.ip_input = TextInput(hint_text='IP Server', multiline=False)
        self.token_input = TextInput(hint_text='Token', multiline=False)
        self.device_input = TextInput(hint_text='Device', multiline=False)
        self.sender_input = TextInput(hint_text='Sender', multiline=False)
        self.add_widget(self.ip_input)
        self.add_widget(self.token_input)
        self.add_widget(self.device_input)
        self.add_widget(self.sender_input)

        for mode in ['Dewa', 'Hantu', 'Iblis']:
            btn = Button(text=f'Mode {mode}')
            btn.bind(on_press=lambda instance, m=mode: self.send_command(m))
            self.add_widget(btn)

    def send_command(self, mode):
        url = f"http://{self.ip_input.text}/marsyah"
        payload = {
            "token": self.token_input.text,
            "device": self.device_input.text,
            "sender": self.sender_input.text,
            "command": mode
        }
        try:
            requests.post(url, json=payload)
        except Exception as e:
            print("Gagal kirim:", e)

class MarsyahApp(App):
    def build(self):
        return MarsyahUI()

MarsyahApp().run()
