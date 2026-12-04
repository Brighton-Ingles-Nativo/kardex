/*M!999999\- enable the sandbox mode */ 
-- MariaDB dump 10.19  Distrib 10.11.14-MariaDB, for debian-linux-gnu (x86_64)
--
-- Host: localhost    Database: arbeul
-- ------------------------------------------------------
-- Server version	10.11.14-MariaDB-0ubuntu0.24.04.1

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `course`
--

DROP TABLE IF EXISTS `course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `course` (
  `id` int(11) NOT NULL,
  `id_curso` int(11) DEFAULT NULL,
  `nombre` varchar(255) DEFAULT NULL,
  `descripcion` text DEFAULT NULL,
  `instructor_id` int(11) DEFAULT NULL,
  `tipo` int(11) DEFAULT NULL,
  `level` int(11) NOT NULL,
  `precio` decimal(10,2) DEFAULT NULL,
  `imagen` text DEFAULT NULL,
  `url` varchar(255) DEFAULT NULL,
  `languaje` varchar(11) NOT NULL,
  `status` int(11) NOT NULL,
  `fecha_inicio` date DEFAULT NULL,
  `fecha_fin` date DEFAULT NULL,
  `sesiones` int(11) NOT NULL,
  `duration` time DEFAULT NULL,
  `participantes` int(11) DEFAULT NULL,
  `dirigido` text NOT NULL,
  `rating` int(11) NOT NULL,
  `requisitos` text NOT NULL,
  `habilidades` text NOT NULL,
  `updated` datetime DEFAULT NULL,
  `edited` datetime DEFAULT NULL,
  `joined` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id_curso` (`id_curso`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course`
--

LOCK TABLES `course` WRITE;
/*!40000 ALTER TABLE `course` DISABLE KEYS */;
INSERT INTO `course` VALUES
(1,789572,'Matemáticas Básicas: Fundamentos esenciales para el razonamiento lógico y la resolución de problemas','Aprende los conceptos fundamentales de matemáticas',1,1,1,49.99,'https://static.resources.arbeul.com/resources/cyberpunk-2077-videogame-screenshot-1920x1080_474669-mm-90.jpg','data-class-1-1235','ES',1,'2024-05-01','2024-06-30',7,'04:36:13',123,'Estudiantes y profesionales que buscan fortalecer sus habilidades en el razonamiento lógico y la resolución de problemas matemáticos, sin importar su nivel previo en la materia.',0,'No se requieren conocimientos previos. Este curso está diseñado para estudiantes que deseen reforzar o adquirir conocimientos fundamentales en matemáticas. Es ideal para personas que buscan una base sólida en matemáticas antes de avanzar a niveles superiores.','[\"Este curso proporciona una sólida base en los principios fundamentales de la matemática, lo que es crucial para cualquier campo que requiera habilidades cuantitativas. Los estudiantes aprenderán a trabajar con números, operaciones básicas, y conceptos como álgebra y geometría, sentando las bases para estudios más avanzados en ciencias y tecnología.\", \"A través de la práctica constante, los estudiantes desarrollarán la habilidad de abordar y resolver problemas matemáticos de manera lógica y estructurada. Esta capacidad es esencial no solo en matemáticas, sino también en la vida cotidiana y en la resolución de problemas en diversas áreas profesionales.\", \"El curso fomenta un enfoque analítico, enseñando a los estudiantes a descomponer problemas complejos en partes más manejables, permitiendo soluciones más efectivas. Esta habilidad es valiosa en cualquier carrera que requiera un pensamiento metódico y razonado.\", \"Este curso prepara a los estudiantes para enfrentar con confianza cursos más avanzados en matemáticas y disciplinas relacionadas. Al dominar los conceptos básicos, los estudiantes estarán mejor equipados para enfrentar desafíos académicos futuros en áreas como la ingeniería, la física, y la economía.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(2,976328,'Programación en Python: Introducción al lenguaje de programación versátil y ampliamente utilizado','Aprende a programar en Python desde cero',2,2,2,79.99,'https://static.resources.arbeul.com/resources/cyberpunk-2077-4k-2020-game-jd-1920x1080.jpg','data-class-2-6768','ES',1,'2024-06-15','2024-08-15',7,'01:43:48',675,'Principiantes en programación, estudiantes y profesionales de diversas áreas que deseen aprender un lenguaje de programación versátil y ampliamente utilizado.',0,'Conocimientos básicos de informática y familiaridad con el uso de una computadora. No se requiere experiencia previa en programación, ya que el curso comenzará desde lo más básico.','[\"Los estudiantes aprenderán los fundamentos de la programación, incluyendo la sintaxis básica, estructuras de control como bucles y condicionales, y la manipulación de datos. Esto les permitirá escribir scripts sencillos y comenzar a resolver problemas programáticos de manera efectiva.\", \"El curso enseña a pensar como un programador, desarrollando la habilidad de construir algoritmos para resolver problemas específicos. Esta habilidad es crucial para cualquier proyecto de desarrollo de software y es la base para aprender otros lenguajes de programación en el futuro.\", \"Los estudiantes aprenderán a manejar diferentes tipos de datos, como cadenas, listas y diccionarios, y a utilizar Python para realizar operaciones complejas sobre ellos. Esta habilidad es especialmente útil en áreas como la ciencia de datos y la automatización de procesos.\", \"Una de las mayores ventajas de Python es su capacidad para automatizar tareas repetitivas. Los estudiantes aprenderán a escribir scripts que pueden realizar tareas como la gestión de archivos, el procesamiento de datos y la interacción con APIs, ahorrando tiempo y aumentando la eficiencia.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(3,825392,'Administración de Empresas: Adquisición de habilidades estratégicas para la gestión empresarial efectiva','Conceptos clave para administrar un negocio',3,1,1,59.99,'https://static.resources.arbeul.com/resources/wallpaper_cyberpunk_2077_phantom_liberty_01_1920x1080.jpg','data-class-4-1969','ES',1,'2024-07-01','2024-09-01',7,'07:44:14',789,'Emprendedores, gerentes y profesionales interesados en mejorar sus habilidades de gestión y administración de negocios.',0,'Conocimientos básicos de matemáticas y habilidades en lectura y escritura. Se recomienda un interés en el funcionamiento de las empresas y una motivación para aprender sobre gestión y estrategias empresariales.','[\"Este curso ofrece una comprensión profunda de cómo formular y ejecutar estrategias empresariales que impulsen el crecimiento y la competitividad de una empresa. Los estudiantes aprenderán a analizar el entorno empresarial, identificar oportunidades de mercado y desarrollar planes estratégicos efectivos.\", \"La habilidad para gestionar equipos y maximizar el potencial del personal es crucial en cualquier negocio. El curso enseña técnicas de liderazgo, motivación y gestión de conflictos, permitiendo a los estudiantes crear un entorno de trabajo productivo y armonioso.\", \"Los estudiantes adquirirán las habilidades necesarias para gestionar las finanzas de una empresa, incluyendo la elaboración de presupuestos, la proyección de flujos de efectivo y la evaluación de inversiones. Esta habilidad es esencial para mantener la estabilidad financiera y asegurar el crecimiento sostenible de la empresa.\", \"Este curso prepara a los estudiantes para tomar decisiones informadas y estratégicas en situaciones complejas. Se les enseñará a evaluar riesgos, analizar datos y considerar múltiples perspectivas antes de tomar decisiones que afecten a la organización.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(4,236487,'Programación Avanzada: Profundización en algoritmos complejos y desarrollo de software de alto rendimiento','Este curso aborda temas avanzados de programación en varios lenguajes.',4,1,1,99.99,'https://static.resources.arbeul.com/resources/wp9596458.webp','programacion_avanzada','ES',1,'2024-06-01','2024-07-15',7,'07:00:12',50,'Programadores con experiencia que desean profundizar en algoritmos complejos y desarrollo de software de alto rendimiento.',0,'Conocimiento intermedio de al menos un lenguaje de programación, preferiblemente Python, C++, o Java. Familiaridad con conceptos básicos de estructuras de datos y algoritmos es altamente recomendable.','[\"Los estudiantes aprenderán a diseñar y optimizar algoritmos que resuelvan problemas complejos de manera eficiente. Esto incluye el estudio de estructuras de datos avanzadas, técnicas de optimización y la implementación de soluciones escalables que pueden manejar grandes volúmenes de datos.\", \"El curso se enfoca en la creación de software que no solo funcione correctamente, sino que también sea rápido y eficiente. Los estudiantes aprenderán a identificar cuellos de botella en el rendimiento y a aplicar técnicas avanzadas para mejorar la velocidad y la eficiencia del software.\", \"Una comprensión profunda de las estructuras de datos es crucial para cualquier programador avanzado. Los estudiantes aprenderán a utilizar y manipular estructuras como árboles, grafos y colas de prioridad, lo que les permitirá resolver problemas de programación de manera más efectiva.\", \"Este curso no se limita a un solo lenguaje de programación. Los estudiantes aprenderán a utilizar múltiples lenguajes y herramientas para resolver problemas específicos, lo que les permitirá elegir el mejor enfoque para cada proyecto.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(5,872352,'Diseño Gráfico: Dominio de las técnicas y herramientas para la creación de diseños profesionales','Aprende técnicas de diseño gráfico con herramientas populares como Adobe Photoshop e Illustrator.',5,1,1,79.99,'https://static.resources.arbeul.com/resources/scavenger-cityscape-cyberpunk-5k-en-1920x1080.jpg','diseno_grafico','ES',1,'2024-06-15','2024-08-01',7,'01:29:22',40,'Creativos, diseñadores y profesionales interesados en dominar las técnicas y herramientas para la creación de diseños visuales impactantes.',0,'Conocimientos básicos de informática y manejo de programas como Adobe Photoshop o Illustrator son recomendables, pero no esenciales. Creatividad e interés en el diseño visual son fundamentales para aprovechar al máximo el curso.','[\"Los estudiantes aprenderán a utilizar herramientas de diseño gráfico de nivel profesional para crear gráficos impactantes. Esto incluye la manipulación de imágenes, la creación de vectores y la composición de elementos visuales para crear diseños estéticamente atractivos.\", \"El curso enseña los principios fundamentales del diseño visual, como la teoría del color, la tipografía y la composición. Estos conceptos son esenciales para crear diseños que no solo sean visualmente atractivos, sino que también comuniquen eficazmente el mensaje deseado.\", \"Los estudiantes aprenderán a diseñar logotipos, paletas de colores y estilos gráficos que definan la identidad visual de una marca. Esta habilidad es crucial para quienes deseen trabajar en branding y diseño de identidad corporativa.\", \"Al final del curso, los estudiantes serán capaces de crear gráficos de alta calidad que pueden ser utilizados en una variedad de medios, desde publicaciones impresas hasta sitios web y redes sociales.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(6,982736,'Marketing Digital: Implementación de estrategias digitales para el posicionamiento y crecimiento de marcas','Descubre estrategias efectivas de marketing en línea para promocionar productos y servicios.',6,1,1,59.99,'https://static.resources.arbeul.com/resources/m2q8g4e2rhg41.jpg','marketing_digital','ES',1,'2024-07-01','2024-08-15',7,'04:57:32',60,'Empresarios, profesionales de marketing y estudiantes que desean aprender a implementar estrategias digitales para el crecimiento y posicionamiento de marcas.',0,'Conocimientos básicos de informática e internet. No se requiere experiencia previa en marketing, pero es útil tener una comprensión general de las plataformas digitales y las redes sociales.','[\"Los estudiantes aprenderán a desarrollar y ejecutar estrategias de marketing digital que aumenten la visibilidad y el alcance de una marca. Esto incluye la planificación de campañas publicitarias, la creación de contenido atractivo y la utilización de diversas plataformas digitales para llegar al público objetivo.\", \"El curso enseña técnicas para mejorar la visibilidad de un sitio web en los motores de búsqueda, lo que es crucial para atraer tráfico orgánico. Los estudiantes aprenderán a realizar investigaciones de palabras clave, optimizar el contenido del sitio y analizar el rendimiento de SEO.\", \"Los estudiantes aprenderán a crear y gestionar campañas publicitarias en plataformas como Google Ads y Facebook Ads. Esto incluye la segmentación de audiencias, la configuración de presupuestos y la medición del rendimiento de las campañas para maximizar el retorno de la inversión.\", \"Este curso enseña a utilizar herramientas de análisis como Google Analytics para monitorear y evaluar el rendimiento de las campañas digitales. Los estudiantes aprenderán a interpretar datos y hacer ajustes informados para mejorar los resultados.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(7,981273,'Fotografía Profesional: Técnicas avanzadas para la captura de imágenes de alta calidad y valor artístico','Aprende los fundamentos de la fotografía y técnicas avanzadas para tomar fotos profesionales.',7,1,1,89.99,'https://static.resources.arbeul.com/resources/1345373.png','fotografia_profesional','ES',1,'2024-07-15','2024-09-01',7,'07:36:29',30,'Fotógrafos aficionados y profesionales que buscan perfeccionar sus habilidades en la captura de imágenes de alta calidad y valor artístico.',0,'Conocimientos básicos de manejo de cámaras fotográficas. Se recomienda tener una cámara DSLR o mirrorless para aprovechar al máximo el curso. No es necesario tener experiencia previa en fotografía, pero se valorará la pasión por la captura de imágenes.','[\"Los estudiantes aprenderán a utilizar técnicas avanzadas de composición, iluminación y postproducción para crear imágenes de alta calidad. Esto incluye el uso de equipos profesionales y la aplicación de conocimientos técnicos para capturar fotos impresionantes.\", \"El curso ofrece una formación detallada en el uso de cámaras DSLR y sin espejo, incluyendo la configuración manual de parámetros como la apertura, la velocidad de obturación y el ISO. Esta habilidad es fundamental para cualquier fotógrafo que desee tener un control completo sobre el proceso de captura.\", \"Los estudiantes aprenderán a utilizar software de edición como Adobe Lightroom y Photoshop para mejorar sus fotos, corrigiendo la exposición, ajustando los colores y aplicando efectos creativos. La edición es una parte esencial del proceso fotográfico y puede transformar una buena foto en una obra maestra.\", \"A lo largo del curso, los estudiantes explorarán diferentes géneros y estilos de fotografía, lo que les ayudará a desarrollar su propia voz visual. Tener un estilo distintivo es crucial para destacarse en el competitivo mundo de la fotografía profesional.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(8,522368,'Desarrollo Web Full Stack: Dominio integral del desarrollo web, desde el front-end hasta el back-end','Conviértete en un desarrollador web completo aprendiendo tanto el frontend como el backend.',8,1,1,119.99,'https://static.resources.arbeul.com/resources/1345343.png','desarrollo_web_fullstack','ES',1,'2024-08-01','2024-09-15',7,'04:38:22',70,'Desarrolladores aspirantes y profesionales que desean dominar tanto el front-end como el back-end del desarrollo web.',0,'Conocimientos básicos de programación en HTML, CSS y JavaScript. Se recomienda tener experiencia previa en desarrollo web, aunque el curso comenzará con una revisión de los conceptos fundamentales.','[\"Los estudiantes aprenderán a diseñar y desarrollar interfaces de usuario atractivas y funcionales, asegurando una experiencia de usuario intuitiva. Esto incluye el uso de HTML, CSS y JavaScript, así como el conocimiento de principios de diseño centrado en el usuario.\", \"Este curso enseña a construir aplicaciones web que respondan interactivamente a las acciones del usuario. Los estudiantes aprenderán a utilizar frameworks front-end como React o Angular, y a conectar estas aplicaciones con bases de datos y APIs.\", \"El curso incluye una formación en bases de datos relacionales y no relacionales, permitiendo a los estudiantes almacenar, consultar y gestionar datos de manera eficiente. Esta habilidad es esencial para el desarrollo de aplicaciones que requieren la persistencia de datos, como sistemas de gestión de contenidos y plataformas de comercio electrónico.\", \"Los estudiantes adquirirán una comprensión completa de todo el stack tecnológico necesario para el desarrollo web, desde la creación de servidores backend utilizando Node.js o PHP, hasta la implementación de sistemas de seguridad y escalabilidad.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(9,982370,'Inglés Avanzado: Perfeccionamiento del dominio del idioma inglés para una comunicación fluida y precisa','Mejora tus habilidades en el idioma inglés con este curso diseñado para estudiantes avanzados.',9,1,1,69.99,'https://static.resources.arbeul.com/resources/futuristic-city-cyberpunk-neon-street-digital-art-4k-f5-1920x1080.jpg','ingles_avanzado','ES',1,'2024-08-15','2024-10-01',7,'07:31:51',50,'Estudiantes avanzados de inglés que buscan perfeccionar sus habilidades para lograr una comunicación fluida y precisa en contextos académicos y profesionales.',0,'Conocimientos intermedios de inglés, incluyendo gramática básica y habilidades de lectura y escritura. Es ideal para estudiantes que ya pueden mantener conversaciones en inglés y desean mejorar su fluidez y precisión.','[\"Los estudiantes perfeccionarán su comprensión y uso de estructuras gramaticales complejas, lo que les permitirá comunicarse con mayor precisión y elegancia en inglés. Esta habilidad es crucial para quienes necesitan escribir y hablar en contextos formales o académicos.\", \"El curso introduce a los estudiantes a un vocabulario más sofisticado y especializado, que les permitirá expresarse con mayor exactitud y matiz. Esto es especialmente útil para profesionales que necesitan utilizar un inglés técnico o específico de la industria.\", \"Los estudiantes tendrán muchas oportunidades para practicar sus habilidades orales en inglés, lo que mejorará su fluidez y confianza al hablar. La práctica en conversaciones reales es clave para alcanzar un nivel avanzado en cualquier idioma.\", \"Los estudiantes aprenderán a redactar documentos formales, ensayos y otros tipos de textos en inglés, utilizando un estilo claro y coherente. Esta habilidad es esencial para cualquier persona que necesite escribir en inglés en un contexto profesional o académico.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(10,982737,'Cocina Internacional: Exploración de las técnicas culinarias y recetas emblemáticas de diversas culturas','Descubre recetas y técnicas de cocina de diferentes partes del mundo con chefs profesionales.',10,1,1,49.99,'https://static.resources.arbeul.com/resources/cyberpunk-hd-tattoo-djtlu344qu6zfwjr.jpg','cocina_internacional','ES',1,'2024-09-01','2024-10-15',7,'07:04:10',40,'Cocineros aficionados y profesionales interesados en explorar y dominar las técnicas culinarias y recetas de diversas culturas alrededor del mundo.',0,'No se requiere experiencia previa en cocina, pero se recomienda tener conocimientos básicos de cocina doméstica. Es ideal para personas con un interés en explorar diferentes culturas culinarias y mejorar sus habilidades en la cocina.','[\"Los estudiantes aprenderán a cocinar una amplia variedad de platos de diferentes culturas, lo que les permitirá expandir su repertorio culinario y sorprender a sus comensales con sabores auténticos de todo el mundo.\", \"El curso enseña técnicas avanzadas de cocina que son esenciales para la preparación de platos complejos. Esto incluye la correcta manipulación de ingredientes, el uso de herramientas profesionales y la aplicación de métodos de cocción especializados.\", \"Los estudiantes aprenderán a utilizar ingredientes poco comunes en su cocina diaria, entendiendo cómo combinarlos para crear platos equilibrados y sabrosos. Esta habilidad es esencial para quienes desean innovar en la cocina y ofrecer experiencias gastronómicas únicas.\", \"Además de cocinar, los estudiantes aprenderán a presentar sus platos de manera atractiva y profesional. La presentación es un aspecto crucial en la gastronomía, ya que la apariencia de un plato puede influir significativamente en la percepción del sabor.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(11,983842,'Fotografía de Paisajes: Dominio de las técnicas para capturar la belleza natural y crear fotografías impactantes','Aprende a capturar la belleza de los paisajes con técnicas de fotografía específicas.',11,1,1,79.99,'https://static.resources.arbeul.com/resources/dfnrmpx-c90a041c-0d98-4e66-a716-a22695434237.jpg','fotografia_paisajes','ES',1,'2024-09-15','2024-11-01',7,'04:41:31',30,'Fotógrafos y amantes de la naturaleza que desean aprender a capturar la belleza natural de paisajes con técnicas especializadas.',0,'Conocimientos básicos de fotografía y manejo de una cámara. Es recomendable tener una cámara DSLR o mirrorless para aprovechar al máximo el curso. No se necesita experiencia en fotografía de paisajes, pero se valorará el interés en la naturaleza y la fotografía al aire libre.','[\"Los estudiantes aprenderán a utilizar las reglas de composición para crear imágenes visualmente impactantes. Esto incluye el uso de la regla de los tercios, la simetría, y otros principios de diseño para guiar la mirada del espectador a través de la foto.\", \"Este curso enseña a trabajar con la luz disponible en entornos naturales, lo que es fundamental en la fotografía de paisajes. Los estudiantes aprenderán a aprovechar las diferentes condiciones de luz, como la hora dorada y la hora azul, para capturar la belleza natural de los paisajes.\", \"Los estudiantes adquirirán habilidades en la edición de fotos utilizando software como Lightroom o Photoshop para mejorar sus imágenes. Esto incluye ajustes en la exposición, el contraste y la saturación, así como técnicas avanzadas para mejorar los detalles y la nitidez.\", \"Al finalizar el curso, los estudiantes habrán creado un portafolio de imágenes de paisajes que refleje su estilo y habilidades como fotógrafos. Este portafolio es esencial para aquellos que desean profesionalizarse en la fotografía de naturaleza.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(12,674839,'Programación en Python: Especialización en el lenguaje de programación líder en el ámbito del análisis de datos y la automatización','Domina el lenguaje de programación Python desde los conceptos básicos hasta avanzados.',12,1,1,99.99,'https://static.resources.arbeul.com/resources/kemal-reevs-in-the-future-world-of-cyberpunk-2077-922urpwjk60hntka.jpg','programacion_python','ES',1,'2024-10-01','2024-11-15',7,'04:08:02',80,'Programadores y analistas de datos que buscan especializarse en Python para aplicaciones en análisis de datos y automatización.',0,'Conocimiento intermedio en Python y experiencia previa en programación. Familiaridad con conceptos de análisis de datos y uso de bibliotecas como Pandas o NumPy es recomendable para aprovechar al máximo el curso.','[\"Los estudiantes aprenderán a utilizar Python para analizar grandes volúmenes de datos, extrayendo información valiosa mediante el uso de bibliotecas como Pandas y NumPy. Esta habilidad es crucial en campos como la ciencia de datos, la economía y la investigación científica.\", \"El curso enseña a escribir scripts en Python que pueden automatizar tareas repetitivas, lo que aumenta la eficiencia y reduce el margen de error. Los estudiantes aprenderán a automatizar procesos como la recopilación de datos, el procesamiento de archivos y la gestión de sistemas.\", \"Los estudiantes aprenderán a manejar y analizar grandes volúmenes de datos de manera eficiente. Esto incluye técnicas para limpiar, transformar y visualizar datos, lo que es esencial para quienes trabajan en análisis de datos y big data.\", \"Este curso se centra en el uso de bibliotecas avanzadas de Python que son fundamentales para el análisis de datos y la manipulación de matrices. Los estudiantes aprenderán a realizar operaciones complejas con datos y a aplicar técnicas estadísticas y de aprendizaje automático.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43'),
(13,912734,'Marketing en Redes Sociales: Desarrollo de estrategias efectivas para la gestión de redes sociales y la conexión con la audiencia','Aprende a utilizar las redes sociales como herramientas efectivas de marketing para empresas.',13,1,1,69.99,'https://static.resources.arbeul.com/resources/image_pMPUErAr_1704499983365_raw.webp','marketing_redes_sociales','ES',1,'2024-10-15','2024-12-01',7,'07:04:51',60,'Profesionales de marketing y dueños de negocios que desean desarrollar estrategias efectivas para gestionar redes sociales y conectar con su audiencia.',0,'Conocimientos básicos de informática y redes sociales. No se requiere experiencia previa en marketing digital, pero es útil tener una comprensión general de cómo funcionan las principales plataformas de redes sociales.','[\"Los estudiantes aprenderán a desarrollar contenido visual y textual que capte la atención del público objetivo y fomente la interacción. Esto incluye la creación de posts, videos, y campañas que se alineen con la identidad de la marca y resuenen con los seguidores.\", \"Este curso enseña a planificar, ejecutar y optimizar campañas publicitarias en redes sociales como Facebook, Instagram, y Twitter. Los estudiantes aprenderán a segmentar audiencias, establecer presupuestos y medir el rendimiento de las campañas para asegurar un retorno de inversión positivo.\", \"Los estudiantes aprenderán a utilizar herramientas de análisis para monitorear el rendimiento de sus esfuerzos en redes sociales. Esto incluye el seguimiento de métricas clave como el engagement, el alcance y la conversión, lo que les permitirá ajustar sus estrategias en tiempo real.\", \"El curso enseña técnicas para aumentar la interacción con la audiencia y hacer crecer la base de seguidores de manera orgánica. Esto incluye la utilización de hashtags, la programación de publicaciones, y la colaboración con influencers para maximizar la visibilidad y la participación.\"]','2024-05-28 21:23:43',NULL,'2024-05-28 21:23:43');
/*!40000 ALTER TABLE `course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course_module`
--

DROP TABLE IF EXISTS `course_module`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_module` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) DEFAULT NULL,
  `id_modulo` int(11) DEFAULT NULL,
  `titulo` varchar(255) DEFAULT NULL,
  `module_count` int(11) NOT NULL,
  `editado` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `joined` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_module`
--

LOCK TABLES `course_module` WRITE;
/*!40000 ALTER TABLE `course_module` DISABLE KEYS */;
INSERT INTO `course_module` VALUES
(1,789572,9886541,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(2,789572,8293645,'Introducción a las Matemáticas',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(3,789572,2354978,'Operaciones Básicas',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(4,976328,7994978,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(5,976328,4286732,'Fundamentos de Python',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(6,976328,7321894,'Estructuras de Control en Python',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(7,825392,6656560,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(8,825392,5397241,'Introducción a la Administración',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(9,825392,1947238,'Planificación Estratégica',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(10,236487,2289383,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(11,236487,9845617,'Programación Orientada a Objetos',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(12,236487,1768239,'Patrones de Diseño Avanzados',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(13,872352,1441145,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(14,872352,3984612,'Principios de Diseño',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(15,872352,5271348,'Herramientas de Diseño Gráfico',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(16,982736,5363370,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(17,982736,7182934,'Fundamentos de Marketing Digital',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(18,982736,1892734,'Estrategias de Contenido',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(19,981273,3687163,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(20,981273,3452981,'Fundamentos de Fotografía',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(21,981273,9823417,'Iluminación y Composición',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(22,522368,9441770,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(23,522368,6782934,'Frontend Development',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(24,522368,2347819,'Backend Development',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(25,982370,3108138,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(26,982370,9872341,'Gramática Avanzada',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(27,982370,6723491,'Conversación y Expresión Oral',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(28,982737,4062827,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(29,982737,3478123,'Cocina Asiática',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(30,982737,9873461,'Cocina Mediterránea',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(31,983842,8268504,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(32,983842,1283467,'Técnicas de Fotografía de Paisajes',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(33,983842,2897345,'Edición y Postproducción',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(34,674839,7405657,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(35,674839,4328917,'Introducción a Python para Principiantes',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(36,674839,5871234,'Manejo de Datos con Python',3,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(37,912734,2361586,'Introducción',1,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(38,912734,1392874,'Estrategias de Marketing en Facebook',2,'2024-07-13 02:52:00','2024-07-13 02:52:00'),
(39,912734,7123984,'Publicidad en Instagram',3,'2024-07-13 02:52:00','2024-07-13 02:52:00');
/*!40000 ALTER TABLE `course_module` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course_resources`
--

DROP TABLE IF EXISTS `course_resources`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_resources` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_course` int(11) NOT NULL,
  `id_session` int(11) DEFAULT NULL,
  `title` varchar(255) NOT NULL,
  `description` text DEFAULT NULL,
  `resource_type` enum('PDF','Video','Article','Book','Website','Other') NOT NULL,
  `url` varchar(255) DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `author` varchar(255) DEFAULT NULL,
  `publication_date` date DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `tags` varchar(255) DEFAULT NULL,
  `language` varchar(50) DEFAULT NULL,
  `visibility` enum('public','private','restricted') NOT NULL,
  `license` varchar(100) DEFAULT NULL,
  `download_count` int(11) DEFAULT 0,
  `file_size` int(11) DEFAULT NULL,
  `thumbnail_url` varchar(255) DEFAULT NULL,
  `joined` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_resources`
--

LOCK TABLES `course_resources` WRITE;
/*!40000 ALTER TABLE `course_resources` DISABLE KEYS */;
INSERT INTO `course_resources` VALUES
(1,789572,13721809,'Introduction to SQL','A comprehensive guide to SQL, covering basic to advanced topics.','PDF','http://example.com/resources/introduction-to-sql.pdf','/resources/introduction-to-sql.pdf','John Doe','2023-01-15','2024-05-19 17:18:33','2024-05-19 17:18:33','SQL,Database,Introduction','English','public','Creative Commons',150,204800,'http://example.com/thumbnails/introduction-to-sql.png',NULL),
(2,789572,13721809,'Advanced SQL Queries','This resource provides examples of advanced SQL queries and optimization techniques.','Article','http://example.com/resources/advanced-sql-queries.html',NULL,'Jane Smith','2023-02-20','2024-05-19 17:18:33','2024-05-19 17:18:33','SQL,Advanced,Queries,Optimization','English','restricted','Creative Commons',75,NULL,'http://example.com/thumbnails/advanced-sql-queries.png',NULL),
(3,789572,13721809,'Database Design Principles','An in-depth look at the principles of designing efficient and scalable databases.','Video','http://example.com/resources/database-design-principles.mp4',NULL,'Alice Johnson','2023-03-10','2024-05-19 17:18:33','2024-05-19 17:18:33','Database,Design,Principles','English','private','Creative Commons',200,104857600,'http://example.com/thumbnails/database-design-principles.png',NULL);
/*!40000 ALTER TABLE `course_resources` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `course_sessions`
--

DROP TABLE IF EXISTS `course_sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `course_sessions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) DEFAULT NULL,
  `id_modulo` int(11) DEFAULT NULL,
  `id_session` int(11) DEFAULT NULL,
  `title` varchar(255) DEFAULT NULL,
  `video` varchar(255) DEFAULT NULL,
  `tiempo` varchar(11) DEFAULT NULL,
  `count` int(11) DEFAULT NULL,
  `contador` int(11) NOT NULL,
  `editado` datetime DEFAULT NULL,
  `joined` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=92 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `course_sessions`
--

LOCK TABLES `course_sessions` WRITE;
/*!40000 ALTER TABLE `course_sessions` DISABLE KEYS */;
INSERT INTO `course_sessions` VALUES
(1,789572,8293645,71558267,'Sumando y restando con facilidad','https://www.youtube.com/watch?v=XFkzRNyygfk','15:10',1,2,NULL,'2024-05-12 00:45:34'),
(2,789572,8293645,76686172,'Multiplicando y dividiendo como un experto','https://www.youtube.com/watch?v=u5CVsCnxyXg','20:05',2,3,NULL,'2024-05-12 00:45:34'),
(3,789572,8293645,68756065,'Descifrando ecuaciones básicas','https://www.youtube.com/watch?v=1uYWYWPc9HU','25:12',3,4,NULL,'2024-05-12 00:45:34'),
(4,789572,2354978,13721809,'Fracciones: Dominando la división','https://www.youtube.com/watch?v=7qFfFVSerQo','18:30',1,5,NULL,'2024-05-12 00:45:34'),
(5,789572,2354978,29007521,'Porcentajes: Calculando con precisión','https://www.youtube.com/watch?v=cfOa1a8hYP8','22:45',2,6,NULL,'2024-05-12 00:45:34'),
(6,789572,2354978,92761071,'Razones y proporciones: Aplicaciones en la vida real','https://www.youtube.com/watch?v=n5h0qHwNrHk','27:20',3,7,NULL,'2024-05-12 00:45:34'),
(7,976328,4286732,99005015,'Instalando y configurando Python','https://www.youtube.com/watch?v=TTAU7lLDZYU','16:50',1,2,NULL,'2024-05-12 00:45:34'),
(8,976328,4286732,27852978,'Variables y tipos de datos','https://www.youtube.com/watch?v=8nTFjVm9sTQ','21:15',2,3,NULL,'2024-05-12 00:45:34'),
(9,976328,4286732,97805404,'Operadores y expresiones','https://www.youtube.com/watch?v=LCJblaUkkfc','26:00',3,4,NULL,'2024-05-12 00:45:34'),
(10,976328,7321894,38801421,'Decisiones con condicionales','https://www.youtube.com/watch?v=yI2oS2hoL0k','19:25',1,5,NULL,'2024-05-12 00:45:34'),
(11,976328,7321894,67257566,'Repitiendo con bucles','https://www.youtube.com/watch?v=fHiGbolFFGw','23:40',2,6,NULL,'2024-05-12 00:45:34'),
(12,976328,7321894,30994679,'Funciones: Reutilizando código','https://www.youtube.com/watch?v=GoLJJRIWCLU','28:35',3,7,NULL,'2024-05-12 00:45:34'),
(13,825392,5397241,30978480,'Principios básicos de la administración','https://www.youtube.com/watch?v=DXP1KdZX4io','17:00',1,2,NULL,'2024-05-12 00:45:34'),
(14,825392,5397241,50797253,'Planificación y organización empresarial','https://www.youtube.com/watch?v=7AQSLozK7aA','22:15',2,3,NULL,'2024-05-12 00:45:34'),
(15,825392,5397241,61050831,'Dirección y liderazgo efectivo','https://www.youtube.com/watch?v=QBGaO89cBMI','26:45',3,4,NULL,'2024-05-12 00:45:34'),
(16,825392,1947238,52862396,'Análisis FODA: Conociendo tu empresa','https://www.youtube.com/watch?v=0sFvFVkeGVg','19:30',1,5,NULL,'2024-05-12 00:45:34'),
(17,825392,1947238,70048382,'Definición de objetivos estratégicos','https://www.youtube.com/watch?v=3M_Gg1xAHE4','24:00',2,6,NULL,'2024-05-12 00:45:34'),
(18,825392,1947238,91654724,'Implementación y evaluación de estrategias','https://www.youtube.com/watch?v=BbWBRnDK_AE','29:20',3,7,NULL,'2024-05-12 00:45:34'),
(19,236487,9845617,59239589,'Paradigma de la programación orientada a objetos','https://www.youtube.com/watch?v=vOa--Dhu11M','18:45',1,2,NULL,'2024-05-12 00:45:34'),
(20,236487,9845617,99011555,'Clases y objetos en POO','https://www.youtube.com/watch?v=2Lpw3yMCWro','22:20',2,3,NULL,'2024-05-12 00:45:34'),
(21,236487,9845617,39561232,'Herencia y polimorfismo en POO','https://www.youtube.com/watch?v=ejemplo21','27:55',3,4,NULL,'2024-05-12 00:45:34'),
(22,236487,1768239,67438165,'Patrón Singleton: Una instancia única','https://www.youtube.com/watch?v=ejemplo22','16:20',1,5,NULL,'2024-05-12 00:45:34'),
(23,236487,1768239,29618245,'Patrón Observador: Eventos y notificaciones','https://www.youtube.com/watch?v=ejemplo23','21:45',2,6,NULL,'2024-05-12 00:45:34'),
(24,236487,1768239,23554511,'Patrón Fábrica: Creación de objetos dinámicamente','https://www.youtube.com/watch?v=ejemplo24','26:30',3,7,NULL,'2024-05-12 00:45:34'),
(25,872352,3984612,17806711,'Jerarquía visual y organización del contenido','https://www.youtube.com/watch?v=ejemplo25','17:15',1,2,NULL,'2024-05-12 00:45:34'),
(26,872352,3984612,96147803,'Tipografía y elección de colores','https://www.youtube.com/watch?v=ejemplo26','22:30',2,3,NULL,'2024-05-12 00:45:34'),
(27,872352,3984612,60652218,'Rejillas y patrones de diseño','https://www.youtube.com/watch?v=ejemplo27','27:10',3,4,NULL,'2024-05-12 00:45:34'),
(28,872352,5271348,92595462,'Adobe Photoshop: Introducción y fundamentos','https://www.youtube.com/watch?v=ejemplo28','19:00',1,5,NULL,'2024-05-12 00:45:34'),
(29,872352,5271348,92131771,'Illustrator: Creando gráficos vectoriales','https://www.youtube.com/watch?v=ejemplo29','23:55',2,6,NULL,'2024-05-12 00:45:34'),
(30,872352,5271348,82872472,'Canva: Diseño web y gráfico sin necesidad de código','https://www.youtube.com/watch?v=ejemplo30','28:40',3,7,NULL,'2024-05-12 00:45:34'),
(31,982736,7182934,37967051,'¿Qué es el marketing digital y por qué es importante?','https://www.youtube.com/watch?v=ejemplo31','18:50',1,2,NULL,'2024-05-12 00:45:34'),
(32,982736,7182934,18995621,'Estrategias de marketing digital para tu negocio','https://www.youtube.com/watch?v=ejemplo32','23:25',2,3,NULL,'2024-05-12 00:45:34'),
(33,982736,7182934,58854733,'Herramientas y métricas para medir el éxito','https://www.youtube.com/watch?v=ejemplo33','28:10',3,4,NULL,'2024-05-12 00:45:34'),
(34,982736,1892734,48397917,'Creación de contenido de alto impacto','https://www.youtube.com/watch?v=ejemplo34','16:35',1,5,NULL,'2024-05-12 00:45:34'),
(35,982736,1892734,54314276,'Marketing de contenidos en redes sociales','https://www.youtube.com/watch?v=ejemplo35','21:50',2,6,NULL,'2024-05-12 00:45:34'),
(36,982736,1892734,26377635,'SEO y posicionamiento web','https://www.youtube.com/watch?v=ejemplo36','26:40',3,7,NULL,'2024-05-12 00:45:34'),
(37,981273,3452981,46723126,'Triángulo de exposición: Luz, apertura y velocidad','https://www.youtube.com/watch?v=ejemplo37','17:20',1,2,NULL,'2024-05-12 00:45:34'),
(38,981273,3452981,54482731,'Composición y encuadre: La clave de una buena foto','https://www.youtube.com/watch?v=ejemplo38','22:45',2,3,NULL,'2024-05-12 00:45:34'),
(39,981273,3452981,32244278,'Edición básica de fotos con software gratuito','https://www.youtube.com/watch?v=ejemplo39','27:30',3,4,NULL,'2024-05-12 00:45:34'),
(40,981273,9823417,75550977,'Iluminación natural y artificial','https://www.youtube.com/watch?v=ejemplo40','19:15',1,5,NULL,'2024-05-12 00:45:34'),
(41,981273,9823417,92133165,'Composición avanzada: Técnicas para fotos impactantes','https://www.youtube.com/watch?v=ejemplo41','24:30',2,6,NULL,'2024-05-12 00:45:34'),
(42,981273,9823417,45124009,'Edición avanzada de fotos: Retoque y efectos','https://www.youtube.com/watch?v=ejemplo42','29:15',3,7,NULL,'2024-05-12 00:45:34'),
(43,522368,6782934,26998333,'Introducción a HTML: Estructura y semántica','https://www.youtube.com/watch?v=ejemplo43','18:00',1,2,NULL,'2024-05-12 00:45:34'),
(44,522368,6782934,77397420,'CSS: Estilos para darle vida a tu web','https://www.youtube.com/watch?v=ejemplo44','23:35',2,3,NULL,'2024-05-12 00:45:34'),
(45,522368,6782934,28214324,'JavaScript: Interactividad y dinamismo en la web','https://www.youtube.com/watch?v=ejemplo45','28:20',3,4,NULL,'2024-05-12 00:45:34'),
(46,522368,2347819,75546031,'Introducción a Node.js: El servidor de JavaScript','https://www.youtube.com/watch?v=ejemplo46','16:45',1,5,NULL,'2024-05-12 00:45:34'),
(47,522368,2347819,15309408,'Bases de datos con MongoDB: Almacenamiento y consultas','https://www.youtube.com/watch?v=ejemplo47','22:10',2,6,NULL,'2024-05-12 00:45:34'),
(48,522368,2347819,16575617,'APIs: Conectando tu web con otros servicios','https://www.youtube.com/watch?v=ejemplo48','27:55',3,7,NULL,'2024-05-12 00:45:34'),
(49,982370,9872341,25838756,'Sintaxis compleja y estructuras gramaticales','https://www.youtube.com/watch?v=ejemplo49','17:30',1,2,NULL,'2024-05-12 00:45:34'),
(50,982370,9872341,68355818,'Signos de puntuación y uso correcto de la mayúscula','https://www.youtube.com/watch?v=ejemplo50','22:55',2,3,NULL,'2024-05-12 00:45:34'),
(51,982370,9872341,75373936,'Ortografía y redacción para una comunicación efectiva','https://www.youtube.com/watch?v=ejemplo51','27:40',3,4,NULL,'2024-05-12 00:45:34'),
(52,982370,6723491,71802228,'Análisis de textos literarios','https://www.youtube.com/watch?v=ejemplo52','19:00',1,5,NULL,'2024-05-12 00:45:34'),
(53,982370,6723491,32889338,'Redacción de diferentes tipos de textos','https://www.youtube.com/watch?v=ejemplo53','24:25',2,6,NULL,'2024-05-12 00:45:34'),
(54,982370,6723491,26817785,'Comunicación oral efectiva en diferentes contextos','https://www.youtube.com/watch?v=ejemplo54','29:10',3,7,NULL,'2024-05-12 00:45:34'),
(55,982737,3478123,24309803,'Fundamentos de la Cocina Asiática','https://www.youtube.com/watch?v=ejemplo55','22:15',1,2,NULL,'2024-05-12 12:15:48'),
(56,982737,3478123,29984551,'Técnicas de Culinaria Oriental','https://www.youtube.com/watch?v=ejemplo56','27:40',2,3,NULL,'2024-05-12 12:15:48'),
(57,982737,3478123,65882240,'Recetas Tradicionales Asiáticas','https://www.youtube.com/watch?v=ejemplo57','32:05',3,4,NULL,'2024-05-12 12:15:48'),
(58,982737,9873461,50568661,'Sabores del Mediterráneo: Un Viaje Gastronómico','https://www.youtube.com/watch?v=ejemplo58','19:30',1,5,NULL,'2024-05-12 12:15:48'),
(59,982737,9873461,44085479,'Técnicas Culinarias Mediterráneas','https://www.youtube.com/watch?v=ejemplo59','24:55',2,6,NULL,'2024-05-12 12:15:48'),
(60,982737,9873461,57610301,'Recetas Emblemáticas del Mediterráneo','https://www.youtube.com/watch?v=ejemplo60','29:20',3,7,NULL,'2024-05-12 12:15:48'),
(61,983842,1283467,55795073,'Composición y Encuadre en Fotografía de Paisajes','https://www.youtube.com/watch?v=ejemplo61','18:45',1,2,NULL,'2024-05-12 12:15:48'),
(62,983842,1283467,95033355,'Iluminación Natural y Artificial en Paisajes','https://www.youtube.com/watch?v=ejemplo62','23:10',2,3,NULL,'2024-05-12 12:15:48'),
(63,983842,1283467,30003782,'Captura de Paisajes Impresionantes con Técnicas Avanzadas','https://www.youtube.com/watch?v=ejemplo63','28:35',3,4,NULL,'2024-05-12 12:15:48'),
(64,983842,2897345,31585515,'Edición Básica de Fotos de Paisajes','https://www.youtube.com/watch?v=ejemplo64','16:20',1,5,NULL,'2024-05-12 12:15:48'),
(65,983842,2897345,56805119,'Retoque y Efectos Avanzados en Paisajes','https://www.youtube.com/watch?v=ejemplo65','21:45',2,6,NULL,'2024-05-12 12:15:48'),
(66,983842,2897345,89269056,'Creación de Panorámicas y Fotomontajes','https://www.youtube.com/watch?v=ejemplo66','26:10',3,7,NULL,'2024-05-12 12:15:48'),
(67,674839,4328917,87041038,'Primeros Pasos en el Mundo de la Programación con Python','https://www.youtube.com/watch?v=ejemplo67','19:00',1,2,NULL,'2024-05-12 12:15:48'),
(68,674839,234328917,67398025,'Variables, Tipos de Datos y Operadores en Python','https://www.youtube.com/watch?v=ejemplo68','23:35',2,3,NULL,'2024-05-12 12:15:48'),
(69,674839,234328917,64755901,'Sentencias de Control y Estructuras Repetitivas en Python','https://www.youtube.com/watch?v=ejemplo69','28:00',3,4,NULL,'2024-05-12 12:15:48'),
(70,674839,5871234,21585433,'Manejo de Listas y Diccionarios en Python','https://www.youtube.com/watch?v=ejemplo70','16:45',1,5,NULL,'2024-05-12 12:15:48'),
(71,674839,5871234,80326135,'Funciones y Módulos en Python','https://www.youtube.com/watch?v=ejemplo71','22:10',2,6,NULL,'2024-05-12 12:15:48'),
(72,674839,5871234,59096598,'Acceso a Archivos y Bases de Datos con Python','https://www.youtube.com/watch?v=ejemplo72','27:45',3,7,NULL,'2024-05-12 12:15:48'),
(73,912734,1392874,43393479,'Fundamentos del Marketing Digital en Facebook','https://www.youtube.com/watch?v=ejemplo73','18:50',1,2,NULL,'2024-05-12 12:15:48'),
(74,912734,1392874,28566493,'Creación de Páginas y Grupos Efectivos en Facebook','https://www.youtube.com/watch?v=ejemplo74','23:25',2,3,NULL,'2024-05-12 12:15:48'),
(75,912734,1392874,90429810,'Estrategias de Contenido para Facebook','https://www.youtube.com/watch?v=ejemplo75','28:10',3,4,NULL,'2024-05-12 12:15:48'),
(76,912734,7123984,88671797,'Publicidad en Instagram: Alcance y Visibilidad','https://www.youtube.com/watch?v=ejemplo76','16:35',1,5,NULL,'2024-05-12 12:15:48'),
(77,912734,7123984,72069558,'Creación de Anuncios Efectivos en Instagram','https://www.youtube.com/watch?v=ejemplo77','21:50',2,6,NULL,'2024-05-12 12:15:48'),
(78,912734,7123984,83221289,'Análisis de Resultados y Optimización de Campañas en Instagram','https://www.youtube.com/watch?v=ejemplo78','26:40',3,7,NULL,'2024-05-12 12:15:48'),
(79,789572,9886541,96638633,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(80,976328,7994978,73417526,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(81,825392,6656560,41019704,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(82,236487,2289383,39530789,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(83,872352,1441145,60056578,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(84,982736,5363370,18498664,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(85,981273,3687163,83677346,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(86,522368,9441770,98312114,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(87,982370,3108138,72562988,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(88,982737,4062827,62446839,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(89,983842,8268504,39467397,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(90,674839,7405657,73098732,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48'),
(91,912734,2361586,22914744,'Introducción','https://www.youtube.com/watch?v=ejemplo1','05:40',1,1,'2024-07-13 19:18:48','2024-07-13 19:18:48');
/*!40000 ALTER TABLE `course_sessions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exams`
--

DROP TABLE IF EXISTS `exams`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `exams` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) NOT NULL,
  `id_exam` int(11) NOT NULL,
  `questions` int(11) NOT NULL,
  `points` int(11) NOT NULL,
  `estado` int(11) NOT NULL,
  `updated` datetime NOT NULL,
  `joined` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exams`
--

LOCK TABLES `exams` WRITE;
/*!40000 ALTER TABLE `exams` DISABLE KEYS */;
INSERT INTO `exams` VALUES
(1,789572,7801291,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(2,976328,9384934,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(3,825392,1823905,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(4,236487,8964731,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(5,872352,5093731,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(6,982736,6890543,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(7,981273,7901231,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(8,522368,8782302,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(9,982370,9091823,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(10,982737,1082034,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(11,983842,1182721,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(12,674839,1219134,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(13,912734,1376231,3,100,1,'2024-05-28 21:23:43','2024-05-28 21:23:43');
/*!40000 ALTER TABLE `exams` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exams_questions`
--

DROP TABLE IF EXISTS `exams_questions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `exams_questions` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) NOT NULL,
  `id_exam` int(11) NOT NULL,
  `question` text NOT NULL,
  `options` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NOT NULL CHECK (json_valid(`options`)),
  `response` int(11) NOT NULL,
  `updated` datetime NOT NULL,
  `joined` datetime NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exams_questions`
--

LOCK TABLES `exams_questions` WRITE;
/*!40000 ALTER TABLE `exams_questions` DISABLE KEYS */;
INSERT INTO `exams_questions` VALUES
(1,789572,7801291,'¿Cuál es el concepto fundamental de las matemáticas básicas?','[{\"option\": \"Álgebra\", \"correct\": false}, {\"option\": \"Cálculo\", \"correct\": false}, {\"option\": \"Geometría\", \"correct\": false}, {\"option\": \"Aritmética\", \"correct\": true}]',4,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(2,789572,7801291,'¿Qué es el razonamiento lógico?','[{\"option\": \"Proceso para resolver problemas\", \"correct\": true}, {\"option\": \"Uso de fórmulas matemáticas\", \"correct\": false}, {\"option\": \"Memorización de conceptos\", \"correct\": false}, {\"option\": \"Aplicación de la geometría\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(3,789572,7801291,'¿Cómo se aplica la aritmética en la vida cotidiana?','[{\"option\": \"Para resolver ecuaciones complejas\", \"correct\": false}, {\"option\": \"Para contar y medir\", \"correct\": true}, {\"option\": \"Para análisis de datos\", \"correct\": false}, {\"option\": \"Para la programación\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(4,976328,9384934,'¿Qué es Python?','[{\"option\": \"Un tipo de serpiente\", \"correct\": false}, {\"option\": \"Un lenguaje de programación\", \"correct\": true}, {\"option\": \"Un sistema operativo\", \"correct\": false}, {\"option\": \"Un software de diseño gráfico\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(5,976328,9384934,'¿Para qué se utiliza Python?','[{\"option\": \"Desarrollo web\", \"correct\": false}, {\"option\": \"Análisis de datos\", \"correct\": false}, {\"option\": \"Automatización de tareas\", \"correct\": false}, {\"option\": \"Todas las anteriores\", \"correct\": true}]',4,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(6,976328,9384934,'¿Python es un lenguaje de programación de alto nivel?','[{\"option\": \"Sí\", \"correct\": true}, {\"option\": \"No\", \"correct\": false}, {\"option\": \"Depende del uso\", \"correct\": false}, {\"option\": \"No es un lenguaje de programación\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(7,825392,1823905,'¿Qué es la administración de empresas?','[{\"option\": \"Cocinar alimentos\", \"correct\": false}, {\"option\": \"Gestionar un negocio\", \"correct\": true}, {\"option\": \"Diseñar un producto\", \"correct\": false}, {\"option\": \"Realizar fotografías\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(8,825392,1823905,'¿Qué habilidades se necesitan para administrar una empresa?','[{\"option\": \"Estrategia y liderazgo\", \"correct\": true}, {\"option\": \"Cálculo y análisis\", \"correct\": false}, {\"option\": \"Diseño y creatividad\", \"correct\": false}, {\"option\": \"Programación y lógica\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(9,825392,1823905,'¿Cuál es el objetivo principal de la administración de empresas?','[{\"option\": \"Maximizar beneficios\", \"correct\": true}, {\"option\": \"Minimizar costos\", \"correct\": false}, {\"option\": \"Diseñar productos\", \"correct\": false}, {\"option\": \"Gestionar la tecnología\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(10,236487,8964731,'¿Qué es la programación avanzada?','[{\"option\": \"Escribir código simple\", \"correct\": false}, {\"option\": \"Desarrollar algoritmos complejos\", \"correct\": true}, {\"option\": \"Diseñar interfaces gráficas\", \"correct\": false}, {\"option\": \"Utilizar software de diseño\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(11,236487,8964731,'¿Qué lenguajes se utilizan en la programación avanzada?','[{\"option\": \"Solo Python\", \"correct\": false}, {\"option\": \"Python y Java\", \"correct\": false}, {\"option\": \"C, C++ y otros\", \"correct\": true}, {\"option\": \"HTML y CSS\", \"correct\": false}]',3,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(12,236487,8964731,'¿Cuál es el objetivo de la programación avanzada?','[{\"option\": \"Desarrollar código simple\", \"correct\": false}, {\"option\": \"Optimizar el rendimiento del software\", \"correct\": true}, {\"option\": \"Crear diseños visuales\", \"correct\": false}, {\"option\": \"Enseñar matemáticas\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(13,872352,5093731,'¿Qué es el diseño gráfico?','[{\"option\": \"Crear diseños visuales\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Programar en Python\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(14,872352,5093731,'¿Qué herramientas se utilizan en el diseño gráfico?','[{\"option\": \"Adobe Photoshop\", \"correct\": true}, {\"option\": \"Microsoft Word\", \"correct\": false}, {\"option\": \"Python\", \"correct\": false}, {\"option\": \"Visual Studio\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(15,872352,5093731,'¿Cuál es el objetivo del diseño gráfico?','[{\"option\": \"Desarrollar código\", \"correct\": false}, {\"option\": \"Crear contenido visual atractivo\", \"correct\": true}, {\"option\": \"Gestionar negocios\", \"correct\": false}, {\"option\": \"Enseñar matemáticas\", \"correct\": false}]',2,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(16,982736,6890543,'¿Qué es el marketing digital?','[{\"option\": \"Promocionar productos y servicios en línea\", \"correct\": true}, {\"option\": \"Diseñar gráficos\", \"correct\": false}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(17,982736,6890543,'¿Cuáles son las estrategias de marketing digital?','[{\"option\": \"SEO\", \"correct\": true}, {\"option\": \"Cocina internacional\", \"correct\": false}, {\"option\": \"Diseño gráfico\", \"correct\": false}, {\"option\": \"Fotografía\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(18,982736,6890543,'¿Qué plataformas se utilizan en el marketing digital?','[{\"option\": \"Redes sociales\", \"correct\": true}, {\"option\": \"IDE de programación\", \"correct\": false}, {\"option\": \"Herramientas de diseño gráfico\", \"correct\": false}, {\"option\": \"Sistemas operativos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(19,981273,7901231,'¿Qué es la fotografía profesional?','[{\"option\": \"Capturar imágenes de alta calidad\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Cocinar alimentos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(20,981273,7901231,'¿Qué técnicas se utilizan en la fotografía profesional?','[{\"option\": \"Iluminación\", \"correct\": true}, {\"option\": \"Cálculo\", \"correct\": false}, {\"option\": \"Análisis de datos\", \"correct\": false}, {\"option\": \"SEO\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(21,981273,7901231,'¿Cuál es el objetivo de la fotografía profesional?','[{\"option\": \"Capturar momentos especiales\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Gestionar empresas\", \"correct\": false}, {\"option\": \"Programar en Python\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(22,522368,8782302,'¿Qué es el desarrollo web full stack?','[{\"option\": \"Desarrollo integral del frontend y backend\", \"correct\": true}, {\"option\": \"Solo desarrollo frontend\", \"correct\": false}, {\"option\": \"Solo desarrollo backend\", \"correct\": false}, {\"option\": \"Diseño gráfico\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(23,522368,8782302,'¿Qué lenguajes se utilizan en el desarrollo web full stack?','[{\"option\": \"HTML, CSS, JavaScript\", \"correct\": true}, {\"option\": \"Python y Java\", \"correct\": false}, {\"option\": \"C y C++\", \"correct\": false}, {\"option\": \"R y MATLAB\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(24,522368,8782302,'¿Cuál es el objetivo del desarrollo web full stack?','[{\"option\": \"Desarrollar aplicaciones web completas\", \"correct\": true}, {\"option\": \"Solo diseñar interfaces\", \"correct\": false}, {\"option\": \"Solo crear bases de datos\", \"correct\": false}, {\"option\": \"Solo gestionar servidores\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(25,982370,9091823,'¿Qué es el inglés avanzado?','[{\"option\": \"Perfeccionamiento del idioma inglés\", \"correct\": true}, {\"option\": \"Aprender conceptos básicos de inglés\", \"correct\": false}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Diseñar gráficos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(26,982370,9091823,'¿Qué habilidades se mejoran en inglés avanzado?','[{\"option\": \"Comunicación fluida y precisa\", \"correct\": true}, {\"option\": \"Programación\", \"correct\": false}, {\"option\": \"Fotografía\", \"correct\": false}, {\"option\": \"Marketing digital\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(27,982370,9091823,'¿Cuál es el objetivo del curso de inglés avanzado?','[{\"option\": \"Mejorar las habilidades lingüísticas\", \"correct\": true}, {\"option\": \"Cocinar alimentos\", \"correct\": false}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Diseñar gráficos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(28,982737,1082034,'¿Qué es la cocina internacional?','[{\"option\": \"Explorar técnicas culinarias de diversas culturas\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Diseñar gráficos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(29,982737,1082034,'¿Qué técnicas se utilizan en la cocina internacional?','[{\"option\": \"Cortar y cocinar\", \"correct\": true}, {\"option\": \"Programar en Python\", \"correct\": false}, {\"option\": \"Diseñar gráficos\", \"correct\": false}, {\"option\": \"Analizar datos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(30,982737,1082034,'¿Cuál es el objetivo de la cocina internacional?','[{\"option\": \"Aprender recetas de diferentes culturas\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Gestionar empresas\", \"correct\": false}, {\"option\": \"Programar en Python\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(31,983842,1182721,'¿Qué es la fotografía de paisajes?','[{\"option\": \"Capturar la belleza natural\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Cocinar alimentos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(32,983842,1182721,'¿Qué técnicas se utilizan en la fotografía de paisajes?','[{\"option\": \"Composición y luz\", \"correct\": true}, {\"option\": \"SEO\", \"correct\": false}, {\"option\": \"Análisis de datos\", \"correct\": false}, {\"option\": \"Diseño gráfico\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(33,983842,1182721,'¿Cuál es el objetivo de la fotografía de paisajes?','[{\"option\": \"Capturar momentos naturales\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Programar en Python\", \"correct\": false}, {\"option\": \"Diseñar gráficos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(34,674839,1219134,'¿Qué es la programación en Python?','[{\"option\": \"Un lenguaje de programación versátil\", \"correct\": true}, {\"option\": \"Un programa de diseño gráfico\", \"correct\": false}, {\"option\": \"Un método de análisis de datos\", \"correct\": false}, {\"option\": \"Una técnica de marketing digital\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(35,674839,1219134,'¿Qué se puede hacer con Python?','[{\"option\": \"Automatizar tareas\", \"correct\": true}, {\"option\": \"Crear gráficos\", \"correct\": false}, {\"option\": \"Cocinar alimentos\", \"correct\": false}, {\"option\": \"Gestionar empresas\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(36,674839,1219134,'¿Cuál es el objetivo del curso de Python?','[{\"option\": \"Dominar el lenguaje desde conceptos básicos hasta avanzados\", \"correct\": true}, {\"option\": \"Crear diseños visuales\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Enseñar matemáticas\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(37,912734,1376231,'¿Qué es el marketing en redes sociales?','[{\"option\": \"Utilizar redes sociales como herramientas de marketing\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Administrar empresas\", \"correct\": false}, {\"option\": \"Cocinar alimentos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(38,912734,1376231,'¿Cuáles son las estrategias de marketing en redes sociales?','[{\"option\": \"Crear contenido atractivo\", \"correct\": true}, {\"option\": \"Desarrollar software\", \"correct\": false}, {\"option\": \"Programar en Python\", \"correct\": false}, {\"option\": \"Cocinar alimentos\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43'),
(39,912734,1376231,'¿Qué plataformas se utilizan en el marketing en redes sociales?','[{\"option\": \"Facebook e Instagram\", \"correct\": true}, {\"option\": \"Visual Studio\", \"correct\": false}, {\"option\": \"MATLAB\", \"correct\": false}, {\"option\": \"Python\", \"correct\": false}]',1,'2024-05-28 21:23:43','2024-05-28 21:23:43');
/*!40000 ALTER TABLE `exams_questions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `exams_request`
--

DROP TABLE IF EXISTS `exams_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `exams_request` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) DEFAULT NULL,
  `id_exam` int(11) DEFAULT NULL,
  `id_user` int(11) DEFAULT NULL,
  `request` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`request`)),
  `updated` datetime DEFAULT NULL,
  `joined` datetime DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `exams_request`
--

LOCK TABLES `exams_request` WRITE;
/*!40000 ALTER TABLE `exams_request` DISABLE KEYS */;
INSERT INTO `exams_request` VALUES
(16,872352,5093731,1,'[3, 4, 2]','2024-08-20 07:51:08','2024-08-20 07:51:08');
/*!40000 ALTER TABLE `exams_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `groups`
--

DROP TABLE IF EXISTS `groups`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `groups` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(50) NOT NULL,
  `permissions` mediumtext NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `groups`
--

LOCK TABLES `groups` WRITE;
/*!40000 ALTER TABLE `groups` DISABLE KEYS */;
/*!40000 ALTER TABLE `groups` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `instructors`
--

DROP TABLE IF EXISTS `instructors`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `instructors` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `instructor_id` int(11) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `profile_picture` varchar(255) DEFAULT NULL,
  `specialization` varchar(255) DEFAULT NULL,
  `experience` int(11) DEFAULT NULL,
  `linkedin_profile` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `updated_at` datetime DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `instructors`
--

LOCK TABLES `instructors` WRITE;
/*!40000 ALTER TABLE `instructors` DISABLE KEYS */;
INSERT INTO `instructors` VALUES
(1,1,'Carlos','González','carlos.gonzalez@example.com','123-456-7890','Profesor con más de 10 años de experiencia en matemáticas.','https://i.pravatar.cc/300','Matemáticas',10,'https://www.linkedin.com/in/carlosgonzalez','2024-07-02 21:31:11','2024-08-13 07:25:09'),
(2,2,'Ana','Martínez','ana.martinez@example.com','123-456-7891','Ingeniera de software especializada en Python.','https://i.pravatar.cc/301','Programación en Python',8,'https://www.linkedin.com/in/anamartinez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(3,3,'Luis','Hernández','luis.hernandez@example.com','123-456-7892','Especialista en administración de empresas con 15 años de experiencia.','https://i.pravatar.cc/302','Administración de Empresas',15,'https://www.linkedin.com/in/luishernandez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(4,4,'María','López','maria.lopez@example.com','123-456-7893','Experta en programación avanzada y desarrollo de software.','https://i.pravatar.cc/303','Programación Avanzada',12,'https://www.linkedin.com/in/marialopez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(5,5,'José','Pérez','jose.perez@example.com','123-456-7894','Diseñador gráfico con amplia experiencia en Adobe Photoshop e Illustrator.','https://i.pravatar.cc/304','Diseño Gráfico',9,'https://www.linkedin.com/in/joseperez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(6,6,'Laura','Gómez','laura.gomez@example.com','123-456-7895','Especialista en marketing digital con enfoque en estrategias online.','https://i.pravatar.cc/305','Marketing Digital',7,'https://www.linkedin.com/in/lauragomez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(7,7,'Miguel','Díaz','miguel.diaz@example.com','123-456-7896','Fotógrafo profesional con experiencia en técnicas avanzadas de fotografía.','https://i.pravatar.cc/306','Fotografía Profesional',11,'https://www.linkedin.com/in/migueldiaz','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(8,8,'Sofía','Ramírez','sofia.ramirez@example.com','123-456-7897','Desarrolladora web full stack con 6 años de experiencia.','https://i.pravatar.cc/307','Desarrollo Web',6,'https://www.linkedin.com/in/sofiaramirez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(9,9,'Fernando','Vargas','fernando.vargas@example.com','123-456-7898','Profesor de inglés avanzado con certificación TEFL.','https://i.pravatar.cc/308','Inglés Avanzado',10,'https://www.linkedin.com/in/fernandovargas','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(10,10,'Lucía','Torres','lucia.torres@example.com','123-456-7899','Chef profesional especializada en cocina internacional.','https://i.pravatar.cc/309','Cocina Internacional',8,'https://www.linkedin.com/in/luciatorres','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(11,11,'Andrés','Morales','andres.morales@example.com','123-456-7900','Fotógrafo de paisajes con una década de experiencia.','https://i.pravatar.cc/310','Fotografía de Paisajes',10,'https://www.linkedin.com/in/andresmorales','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(12,12,'Elena','Sánchez','elena.sanchez@example.com','123-456-7901','Ingeniera en software y especialista en análisis de datos con Python.','https://i.pravatar.cc/311','Programación en Python',7,'https://www.linkedin.com/in/elenasanchez','2024-07-02 21:31:11','2024-08-13 15:11:28'),
(13,13,'Roberto','Navarro','roberto.navarro@example.com','123-456-7902','Especialista en marketing de redes sociales con enfoque en estrategias efectivas.','https://i.pravatar.cc/312','Marketing en Redes Sociales',9,'https://www.linkedin.com/in/robertonavarro','2024-07-02 21:31:11','2024-08-13 15:11:28');
/*!40000 ALTER TABLE `instructors` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `reviews`
--

DROP TABLE IF EXISTS `reviews`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `reviews` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) DEFAULT NULL,
  `users_id` int(11) DEFAULT NULL,
  `rating` int(11) DEFAULT NULL,
  `review` text DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `id_curso` (`id_curso`),
  KEY `users_id` (`users_id`),
  CONSTRAINT `reviews_ibfk_1` FOREIGN KEY (`id_curso`) REFERENCES `course` (`id_curso`) ON DELETE CASCADE,
  CONSTRAINT `reviews_ibfk_2` FOREIGN KEY (`users_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `reviews_chk_1` CHECK (`rating` between 1 and 5)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `reviews`
--

LOCK TABLES `reviews` WRITE;
/*!40000 ALTER TABLE `reviews` DISABLE KEYS */;
INSERT INTO `reviews` VALUES
(1,789572,1,4,'Excelente curso, muy bien explicado y con material de apoyo completo.','2024-08-12 23:08:26'),
(2,825392,1,5,'El curso es bueno, aunque podría mejorar en algunos aspectos técnicos.','2024-08-12 23:08:26'),
(3,976328,5,4,'Curso muy completo, aunque algunos temas podrían profundizarse más.','2024-08-13 06:21:19'),
(4,976328,6,3,'El contenido es útil, pero la presentación podría ser más dinámica.','2024-08-13 06:21:19'),
(5,825392,6,5,'Excelente curso, superó mis expectativas en todos los aspectos.','2024-08-13 06:21:19'),
(6,976328,7,4,'Buen curso, pero sería mejor con más ejemplos prácticos.','2024-08-13 06:21:19'),
(7,236487,7,4,'Excelente curso, superó mis expectativas en todos los aspectos.','2024-08-13 06:21:19'),
(8,872352,5,5,'¡Increíble! Lo recomendaría a todos los interesados en el tema.','2024-08-13 06:21:19'),
(9,983842,5,4,'Curso muy completo, aunque algunos temas podrían profundizarse más.','2024-08-13 06:21:29'),
(10,789572,6,3,'El contenido es útil, pero la presentación podría ser más dinámica.','2024-08-13 06:21:29'),
(11,825392,4,5,'¡Increíble! Lo recomendaría a todos los interesados en el tema.','2024-08-13 06:21:29'),
(12,976328,1,4,'Excelente curso, muy bien explicado y con material de apoyo completo.','2024-08-13 06:21:29'),
(13,236487,6,4,'¡Increíble! Lo recomendaría a todos los interesados en el tema.','2024-08-13 06:21:29'),
(14,872352,1,5,'Excelente curso, superó mis expectativas en todos los aspectos.','2024-08-13 06:21:29'),
(15,825392,7,5,'Excelente curso, superó mis expectativas en todos los aspectos.','2024-08-13 07:03:00'),
(16,982736,6,4,'Buen curso, pero sería mejor con más ejemplos prácticos.','2024-08-13 07:03:00'),
(17,236487,5,5,'Excelente curso, superó mis expectativas en todos los aspectos.','2024-08-13 07:03:00'),
(18,872352,4,5,'¡Increíble! Lo recomendaría a todos los interesados en el tema.','2024-08-13 07:03:00');
/*!40000 ALTER TABLE `reviews` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `username` varchar(150) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password` varchar(64) NOT NULL,
  `salt` varchar(32) NOT NULL,
  `pic` varchar(250) NOT NULL,
  `name` varchar(50) NOT NULL,
  `lastname` varchar(50) NOT NULL,
  `bio` text DEFAULT NULL,
  `document` varchar(11) DEFAULT NULL,
  `phone` varchar(25) DEFAULT NULL,
  `interest` text DEFAULT NULL,
  `points` int(11) DEFAULT 0,
  `joined` datetime NOT NULL,
  `group` int(11) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users`
--

LOCK TABLES `users` WRITE;
/*!40000 ALTER TABLE `users` DISABLE KEYS */;
INSERT INTO `users` VALUES
(1,'aticona','aticona@roomstudio.pe','b6a329eed4d9727b4759911fca86c2639cedfa7bd606e25a8ddb93a4bf0ed063','469f82003d92adfc582cbe1f423fa157','https://i.pravatar.cc/510','Arturo','Ticona','Esta es una biografía del usuario que está registrado',NULL,NULL,NULL,0,'2024-05-26 17:41:06',1),
(4,'arturo.909','arturo.909@outlook.com','9982d0e61e2d9aa06054dbcd70099b0ef0be93b05d1e2815fa0739e3e809d5c0','decca989b9c1fbed1f1e7fb6ac97c1d2','https://i.pravatar.cc/520','Arturo','Ticona',NULL,NULL,NULL,NULL,0,'2024-08-06 21:08:52',1),
(5,'kvilca','kvilca@isur.edu.pe','220d8fbdb0cd7e1c4ffea1a6f82bc7875ddd27a92b3fd16314d46f247d4a40b8','b1888726305c7ef370304bcb48c6ab33','https://i.pravatar.cc/490','Karina','Vilca',NULL,NULL,NULL,NULL,0,'2024-08-12 23:12:55',1),
(6,'rwarthon','rwarthon@isur.edu.pe','168872bad52c62f8bd7e1a71d384cab6cb7a2a156a15e9bb5e9eb9af18c2b743','1d25e58ce88d0681d14608430d83abef','https://i.pravatar.cc/505','Ruth','Warthon',NULL,NULL,NULL,NULL,0,'2024-08-12 23:31:50',1),
(7,'ftejada','ftejada@isur.edu.pe','2ae68a4c40b976bba38ce12fa215cdb142bfa8dbeecf84eb0727f87689395168','9019125059e0a93553dad344df5ee268','https://i.pravatar.cc/515','Flor','Tejada',NULL,NULL,NULL,NULL,0,'2024-08-13 06:15:37',1);
/*!40000 ALTER TABLE `users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users_course`
--

DROP TABLE IF EXISTS `users_course`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users_course` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `id_curso` int(11) DEFAULT NULL,
  `id_user` int(11) DEFAULT NULL,
  `last_module` int(11) DEFAULT NULL,
  `last_session` int(11) DEFAULT NULL,
  `last_time` time DEFAULT NULL,
  `avance` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`avance`)),
  `exam` tinyint(1) DEFAULT NULL,
  `completado` tinyint(1) DEFAULT NULL,
  `certificado` tinyint(1) DEFAULT NULL,
  `editado` datetime DEFAULT NULL,
  `joined` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users_course`
--

LOCK TABLES `users_course` WRITE;
/*!40000 ALTER TABLE `users_course` DISABLE KEYS */;
INSERT INTO `users_course` VALUES
(9,976328,1,7994978,73417526,'05:20:00','[1,2,3,4,5,6,7]',1,1,0,'2026-05-10 18:45:54','2024-09-25 14:50:35');
/*!40000 ALTER TABLE `users_course` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users_request`
--

DROP TABLE IF EXISTS `users_request`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users_request` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `usuario_id` int(11) NOT NULL,
  `curso_id` int(11) NOT NULL,
  `monto` decimal(10,2) NOT NULL,
  `moneda` varchar(3) NOT NULL,
  `metodo_pago` varchar(50) NOT NULL,
  `estado_pago` enum('iniciado','pendiente','completado','fallido','reembolsado') DEFAULT 'iniciado',
  `fecha_compra` timestamp NULL DEFAULT current_timestamp(),
  `transaccion_id` varchar(100) DEFAULT NULL,
  `referencia_pago` varchar(100) DEFAULT NULL,
  `detalles_pago` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`detalles_pago`)),
  `fecha_actualizacion` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `estado_refund` enum('no_aplica','reembolsado','solicitado','procesando') DEFAULT 'no_aplica',
  PRIMARY KEY (`id`),
  UNIQUE KEY `transaccion_id` (`transaccion_id`),
  UNIQUE KEY `referencia_pago` (`referencia_pago`),
  KEY `usuario_id` (`usuario_id`),
  KEY `curso_id` (`curso_id`),
  CONSTRAINT `users_request_ibfk_1` FOREIGN KEY (`usuario_id`) REFERENCES `users` (`id`),
  CONSTRAINT `users_request_ibfk_2` FOREIGN KEY (`curso_id`) REFERENCES `course` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users_request`
--

LOCK TABLES `users_request` WRITE;
/*!40000 ALTER TABLE `users_request` DISABLE KEYS */;
INSERT INTO `users_request` VALUES
(2,1,1,49.99,'USD','tarjeta','completado','2024-08-30 02:22:06','txn_123456789','ref_001','{\"recibo\": \"RCPT-001\", \"codigo_autorizacion\": \"12345\"}','2024-08-30 02:22:06',NULL),
(4,4,4,79.99,'USD','tarjeta','fallido','2024-08-30 02:23:02','txn_987654321','ref_002','{\"error\": \"Fondos insuficientes\"}','2024-08-30 02:23:02',NULL),
(6,1,2,59.99,'EUR','PayPal','completado','2024-08-30 02:23:46','txn_555555555','ref_003','{\"recibo\": \"RCPT-003\", \"codigo_autorizacion\": \"54321\"}','2024-08-30 02:23:46','reembolsado');
/*!40000 ALTER TABLE `users_request` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `users_session`
--

DROP TABLE IF EXISTS `users_session`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8mb4 */;
CREATE TABLE `users_session` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `hash` varchar(150) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=40 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `users_session`
--

LOCK TABLES `users_session` WRITE;
/*!40000 ALTER TABLE `users_session` DISABLE KEYS */;
/*!40000 ALTER TABLE `users_session` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'arbeul'
--

--
-- Dumping routines for database 'arbeul'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-11-16 18:02:57
