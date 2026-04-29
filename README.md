# Rick & Morty App - Examen Técnico

Una aplicación nativa premium para iOS desarrollada con Swift y UIKit que interactúa con la [API de Rick and Morty](https://rickandmortyapi.com/). Este proyecto demuestra patrones avanzados de desarrollo iOS, incluyendo Arquitectura Limpia (Clean Architecture), MVVM y persistencia con enfoque offline-first.

## 🚀 Funcionalidades

- **Explorador de Personajes**: Navega a través del extenso elenco de personajes de Rick and Morty con información detallada.
- **Guía de Episodios**: Explora todos los episodios y consulta qué personajes aparecieron en ellos.
- **Sistema de Favoritos**: Guarda tus personajes favoritos para un acceso rápido.
- **Modo Offline**: La integración con Core Data asegura que la aplicación funcione sin problemas incluso sin conexión a internet.
- **Seguridad Biométrica**: Protege tus favoritos y datos sensibles utilizando autenticación FaceID/TouchID.
- **Diseño Responsivo**: Totalmente optimizado para diferentes orientaciones y tamaños de pantalla de iPhone.

## 🛠 Stack Tecnológico

- **Lenguaje**: Swift 5.10
- **Framework de UI**: UIKit (Layouts dinámicos y componentes programáticos)
- **Arquitectura**: MVVM + Clean Architecture (Domain, Data, Infrastructure, Presentation)
- **Navegación**: Patrón Coordinator
- **Persistencia**: Core Data
- **Seguridad**: LocalAuthentication (Biometría)
- **Calidad de Código**: Configuración de SwiftLint
- **Pruebas**: XCTest para pruebas Unitarias y de UI

## 🏗 Vista General de la Arquitectura

El proyecto está estructurado siguiendo los principios de **Clean Architecture** para garantizar escalabilidad y facilidad de prueba:

- **Domain (Dominio)**: Contiene Entidades, Casos de Uso e Interfaces de Repositorio. Lógica de negocio pura.
- **Data (Datos)**: Implementa los Repositorios y las Fuentes de Datos (API y Core Data).
- **Infrastructure (Infraestructura)**: Servicios principales como Red (Networking), Persistencia (stack de Core Data) y Autenticación Biométrica.
- **Presentation (Presentación)**: ViewControllers, ViewModels y componentes de UI. Utiliza el patrón Coordinator para una navegación desacoplada.

## 📋 Requisitos

- Xcode 15.0+
- iOS 15.0+
- Swift 5.9+

## ⚙️ Instalación

1. Clona el repositorio:
   ```bash
   git clone https://github.com/LeydidianaOD/App_Rick-_and_murphy.git
   ```
2. Abre `ExamenTecnico_GCarso.xcodeproj` en Xcode.
3. Selecciona tu dispositivo/simulador de destino.
4. Presiona `Cmd + R` para compilar y ejecutar.

## 🧪 Pruebas (Testing)

Para ejecutar la suite de pruebas:
- Selecciona el esquema `ExamenTecnico_GCarso`.
- Presiona `Cmd + U` para ejecutar todas las pruebas Unitarias y de UI.

---

*Desarrollado como una demostración técnica para GCarso.*
