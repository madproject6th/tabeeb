import os
import sys
from datetime import datetime

try:
    from reportlab.lib.pagesizes import letter
    from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
    from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY
    from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak
    from reportlab.lib.colors import HexColor
except ImportError:
    print("reportlab not found. Installing via subprocess...")
    import subprocess
    subprocess.check_call([sys.executable, "-m", "pip", "install", "reportlab"])
    from reportlab.lib.pagesizes import letter
    from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
    from reportlab.lib.enums import TA_CENTER, TA_LEFT, TA_JUSTIFY
    from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak
    from reportlab.lib.colors import HexColor

def create_pdf(filename="Tabeeb_Project_Architecture_Overview.pdf"):
    # Target path in workspace root
    doc = SimpleDocTemplate(
        filename,
        pagesize=letter,
        rightMargin=45,
        leftMargin=45,
        topMargin=45,
        bottomMargin=45
    )

    styles = getSampleStyleSheet()
    
    # Custom Brand Colors
    PRIMARY = HexColor("#0077B6")      # Tabeeb Dark Blue
    SECONDARY = HexColor("#00B4D8")    # Tabeeb Cyan
    TEXT_DARK = HexColor("#0F172A")    # Charcoal Dark
    TEXT_MUTED = HexColor("#475569")   # Slate Gray
    BACKGROUND = HexColor("#F8FAFC")   # Light Slate
    BORDER_COLOR = HexColor("#E2E8F0") # Soft Border

    # Custom Typography Styles
    title_style = ParagraphStyle(
        'CoverTitle',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=28,
        leading=34,
        textColor=PRIMARY,
        alignment=TA_CENTER
    )
    
    subtitle_style = ParagraphStyle(
        'CoverSubtitle',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=15,
        leading=20,
        textColor=TEXT_MUTED,
        alignment=TA_CENTER
    )
    
    section_heading = ParagraphStyle(
        'SectionHeading',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=18,
        leading=22,
        textColor=PRIMARY,
        spaceAfter=8,
        keepWithNext=True
    )
    
    subsection_heading = ParagraphStyle(
        'SubsectionHeading',
        parent=styles['Normal'],
        fontName='Helvetica-Bold',
        fontSize=13,
        leading=16,
        textColor=SECONDARY,
        spaceBefore=10,
        spaceAfter=6,
        keepWithNext=True
    )

    body_style = ParagraphStyle(
        'ProjectBody',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=10,
        leading=14.5,
        textColor=TEXT_DARK,
        spaceAfter=8
    )

    bullet_style = ParagraphStyle(
        'ProjectBullet',
        parent=styles['Normal'],
        fontName='Helvetica',
        fontSize=10,
        leading=14,
        textColor=TEXT_DARK,
        leftIndent=15,
        firstLineIndent=-10,
        spaceAfter=5
    )

    code_style = ParagraphStyle(
        'ProjectCode',
        parent=styles['Normal'],
        fontName='Courier',
        fontSize=8.5,
        leading=11,
        textColor=HexColor("#0969DA")
    )

    story = []

    # ================= PAGE 1: COVER PAGE =================
    story.append(Spacer(1, 100))
    
    # Elegant Decorative Brand Header Bar
    bar_data = [['']]
    bar_table = Table(bar_data, colWidths=[522], rowHeights=[6])
    bar_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), PRIMARY),
        ('BOTTOMPADDING', (0,0), (-1,-1), 0),
        ('TOPPADDING', (0,0), (-1,-1), 0),
    ]))
    story.append(bar_table)
    story.append(Spacer(1, 20))
    
    story.append(Paragraph("TABEEB", title_style))
    story.append(Spacer(1, 8))
    story.append(Paragraph("Premium Telemedicine Platform", subtitle_style))
    story.append(Paragraph("Comprehensive Project & Systems Architecture Document", ParagraphStyle('SubSub', parent=subtitle_style, fontSize=11, textColor=TEXT_MUTED)))
    
    story.append(Spacer(1, 40))
    
    # Info Card Table
    info_data = [
        [Paragraph("<b>Prepared For:</b>", body_style), Paragraph("Zain (Premium Developer Studio)", body_style)],
        [Paragraph("<b>Application Title:</b>", body_style), Paragraph("Tabeeb Telemedicine Platform (Android & iOS)", body_style)],
        [Paragraph("<b>Architecture Version:</b>", body_style), Paragraph("v1.0.0 (High-Fidelity Upgraded)", body_style)],
        [Paragraph("<b>Release Date:</b>", body_style), Paragraph(datetime.now().strftime("%B %d, %Y"), body_style)],
    ]
    info_table = Table(info_data, colWidths=[150, 300])
    info_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), BACKGROUND),
        ('BOX', (0,0), (-1,-1), 1, BORDER_COLOR),
        ('PADDING', (0,0), (-1,-1), 10),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
        ('BOTTOMPADDING', (0,0), (-1,-1), 8),
    ]))
    story.append(info_table)
    
    story.append(Spacer(1, 100))
    story.append(Paragraph("<font color='#0077B6'><b>Document Scope:</b></font> This manual describes the engineering details, data workflows, user interface structures, service layer providers, and premium sliding components powering the Tabeeb Cross-Platform Application.", ParagraphStyle('Abstract', parent=body_style, alignment=TA_JUSTIFY, fontSize=9.5, textColor=TEXT_MUTED)))
    story.append(PageBreak())

    # ================= PAGE 2: SYSTEM ARCHITECTURE & CORE STACK =================
    story.append(Paragraph("1. System Architecture & Core Stack", section_heading))
    story.append(Spacer(1, 6))
    
    story.append(Paragraph("Tabeeb is engineered on top of a highly responsive, modern cross-platform design standard utilizing the Flutter SDK. It establishes clean separations of concerns between the presentation layer, the data services layer, and state management controllers.", body_style))
    
    story.append(Paragraph("Core Technologies Stack", subsection_heading))
    story.append(Paragraph("• <b>Frontend Core:</b> Flutter SDK (^3.38.4) with compiled Dart runtime.", bullet_style))
    story.append(Paragraph("• <b>Layout Engine:</b> Sizer package for absolute responsive coordinate scaling (using dynamic screen width `.w` and height `.h` percentages) ensuring layout parity between 6-inch phones, 10-inch tablets, and web viewports.", bullet_style))
    story.append(Paragraph("• <b>Typography Systems:</b> Custom modern fonts configured globally with Google Fonts (specifically utilizing 'Plus Jakarta Sans' for premium brand layout).", bullet_style))
    story.append(Paragraph("• <b>Image Loader:</b> CachedNetworkImage caching mechanism to optimize CDN latency, memory allocations, and visual placeholders.", bullet_style))
    story.append(Paragraph("• <b>Theme Service:</b> Global theme listener managing instant swapping of light & dark modes throughout the platform without manual widget re-mounts.", bullet_style))

    story.append(Spacer(1, 12))
    story.append(Paragraph("Backend Integration Architecture", subsection_heading))
    story.append(Paragraph("The platform features a hybrid backend infrastructure engineered to maximize reliability and real-time synchronization:", body_style))
    
    backend_data = [
        [Paragraph("<b>Service Module</b>", body_style), Paragraph("<b>Function & Infrastructure</b>", body_style)],
        [Paragraph("Firebase Authentication", body_style), Paragraph("Manages secured authentication workflows, signup, and login validation for both Patient and Doctor users.", body_style)],
        [Paragraph("Firestore NoSQL Database", body_style), Paragraph("Holds role-specific schemas (patient profiles, doctor availability, appointment histories) in real-time collections.", body_style)],
        [Paragraph("Supabase Engine", body_style), Paragraph("Integrates direct relational structures, schema hooks, and backend initialization handles via SupabaseService.", body_style)],
    ]
    backend_table = Table(backend_data, colWidths=[160, 362])
    backend_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), PRIMARY),
        ('TEXTCOLOR', (0,0), (-1,0), HexColor("#FFFFFF")),
        ('PADDING', (0,0), (-1,-1), 8),
        ('GRID', (0,0), (-1,-1), 0.5, BORDER_COLOR),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [HexColor("#FFFFFF"), BACKGROUND]),
        ('VALIGN', (0,0), (-1,-1), 'TOP'),
    ]))
    # Quick fix for headers color inside Paragraph
    backend_data[0][0].style.textColor = HexColor("#FFFFFF")
    backend_data[0][0].style.fontName = 'Helvetica-Bold'
    backend_data[0][1].style.textColor = HexColor("#FFFFFF")
    backend_data[0][1].style.fontName = 'Helvetica-Bold'
    
    story.append(backend_table)
    story.append(PageBreak())

    # ================= PAGE 3: KEY FEATURES & FUNCTIONAL FLOW =================
    story.append(Paragraph("2. Key Features & Functional Flow", section_heading))
    story.append(Spacer(1, 6))
    
    story.append(Paragraph("Tabeeb handles two distinct user roles (Patients and Doctors) in unified binaries, branching user flows dynamically upon Firestore profile authentication lookup:", body_style))
    
    story.append(Paragraph("User Flows & Navigation Modules", subsection_heading))
    story.append(Paragraph("• <b>Onboarding & Auth:</b> Welcomes new installations with interactive Onboarding sliders, funneling users into separate Doctor or Patient Signups or a unified Email/Password Login dashboard.", bullet_style))
    story.append(Paragraph("• <b>Patient Dashboard:</b> Offers specialties selection, search capabilities, featured doctors lists, and a personalized 'Tip of the Day' carousel featuring micro-interactions like bookmarking and clipboard copy sharing.", bullet_style))
    story.append(Paragraph("• <b>Doctor Dashboard:</b> Offers real-time analytics, upcoming schedule calendars, availability timers, and patient consultation details.", bullet_style))
    story.append(Paragraph("• <b>Appointments Booking:</b> Features dynamic calendar slot reservations, patient details forms, and automated status transition engines.", bullet_style))
    story.append(Paragraph("• <b>Consultation Chat Rooms:</b> Provides real-time websocket messaging between doctors and patients, supporting offline delivery status, direct video consultation invitations, and media indicators.", bullet_style))

    story.append(Spacer(1, 12))
    story.append(Paragraph("Consultation Lifecycle", subsection_heading))
    
    flow_data = [
        ["1. Find & Book", "Patient browses specialized doctors, picks an available slot, enters query details, and confirms the session."],
        ["2. Queue Status", "The booking is stored in Firebase as 'pending'. Doctor gets alerted and can confirm/reschedule."],
        ["3. Consult Room", "Once session is active, the chat room unlocks. Direct secure text consultation and HD video triggers become available."],
        ["4. Completion", "Doctor concludes the session. The status is marked as 'completed' and recorded in medical logs."],
    ]
    flow_table_data = []
    for step, desc in flow_data:
        flow_table_data.append([
            Paragraph(f"<b>{step}</b>", ParagraphStyle('StepStyle', parent=body_style, textColor=PRIMARY, fontName='Helvetica-Bold')),
            Paragraph(desc, body_style)
        ])
    
    flow_table = Table(flow_table_data, colWidths=[120, 402])
    flow_table.setStyle(TableStyle([
        ('PADDING', (0,0), (-1,-1), 8),
        ('GRID', (0,0), (-1,-1), 0.5, BORDER_COLOR),
        ('BACKGROUND', (0,0), (0,-1), BACKGROUND),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
    ]))
    story.append(flow_table)
    story.append(PageBreak())

    # ================= PAGE 4: SYSTEM DIRECTORY & PREMIUM INTERACTIONS =================
    story.append(Paragraph("3. Directory Structure & Premium Layouts", section_heading))
    story.append(Spacer(1, 6))
    
    story.append(Paragraph("The source code is organized following highly structured Flutter practices:", body_style))
    
    # Directory Table
    dir_data = [
        ["Directory Path", "Description & Key Responsibility"],
        ["lib/core/", "Global exports, base constants, shared utilities (app_export.dart)."],
        ["lib/models/", "Strict schemas mapping DB json items into typed Dart structures."],
        ["lib/presentation/", "Feature-specific UI controllers, layouts, pages, and components."],
        ["lib/routes/", "Global application navigation route mapping (app_routes.dart)."],
        ["lib/services/", "Stateless DB adapters, notifications, and theme providers."],
        ["lib/theme/", "Branding stylesheets, dark/light styles, design systems (app_theme.dart)."],
        ["lib/widgets/", "Global, reusable UI widgets (custom images, badges, error views)."],
    ]
    dir_table_data = []
    for idx, (path, desc) in enumerate(dir_data):
        is_header = idx == 0
        p_style = ParagraphStyle('DPath', parent=body_style, fontName='Helvetica-Bold', textColor=HexColor("#FFFFFF") if is_header else HexColor("#0969DA"))
        d_style = ParagraphStyle('DDesc', parent=body_style, fontName='Helvetica-Bold' if is_header else 'Helvetica', textColor=HexColor("#FFFFFF") if is_header else TEXT_DARK)
        dir_table_data.append([Paragraph(path, p_style), Paragraph(desc, d_style)])
        
    dir_table = Table(dir_table_data, colWidths=[140, 382])
    dir_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,0), PRIMARY),
        ('PADDING', (0,0), (-1,-1), 6),
        ('GRID', (0,0), (-1,-1), 0.5, BORDER_COLOR),
        ('ROWBACKGROUNDS', (0,1), (-1,-1), [HexColor("#FFFFFF"), BACKGROUND]),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
    ]))
    story.append(dir_table)
    
    story.append(Spacer(1, 14))
    story.append(Paragraph("Premium Support Drawer Sheet Upgrade", subsection_heading))
    story.append(Paragraph("To achieve a premium and cohesive design, the standard alert boxes and basic drawers were upgraded to high-fidelity, sliding modal bottom sheets:", body_style))
    story.append(Paragraph("• <b>Interactive FAQ Accordion:</b> Utilizes custom ExpansionTile widgets inside bordered cards, letting patients and doctors read role-relevant FAQs with fluid micro-animations.", bullet_style))
    story.append(Paragraph("• <b>Tap-to-Copy direct contacts:</b> Configured with custom support handles (email <b>zainn3291@gmail.com</b> and phone <b>+92 316 7269697</b>) displaying success snackbar toasts.", bullet_style))
    story.append(Paragraph("• <b>Validated Support Tickets:</b> Includes text form validators requiring descriptions of 10+ characters, simulating API submission delay, and rendering beautiful floating ticket confirmations.", bullet_style))
    
    story.append(Spacer(1, 20))
    
    # Closing footer bar
    footer_data = [[Paragraph("<b>Tabeeb Telemedicine Platform | Premium UI Architect Manual</b>", ParagraphStyle('Foot', parent=body_style, fontSize=8, textColor=HexColor("#FFFFFF"), alignment=TA_CENTER))]]
    footer_table = Table(footer_data, colWidths=[522], rowHeights=[20])
    footer_table.setStyle(TableStyle([
        ('BACKGROUND', (0,0), (-1,-1), PRIMARY),
        ('BOTTOMPADDING', (0,0), (-1,-1), 4),
        ('TOPPADDING', (0,0), (-1,-1), 4),
        ('VALIGN', (0,0), (-1,-1), 'MIDDLE'),
    ]))
    story.append(footer_table)

    doc.build(story)
    print(f"Successfully generated {filename}")

if __name__ == "__main__":
    create_pdf()
