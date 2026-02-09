from flask import Flask, render_template, request, session, redirect
from flask_sqlalchemy import SQLAlchemy
from flask_mail import Mail
from datetime import datetime
import json
import os
import math
import traceback
from werkzeug.utils import secure_filename
from flask_mail import Message
from flask_ckeditor import CKEditor
from werkzeug.security import generate_password_hash, check_password_hash
import re

# connecting config json file with main.py

with open('config.json', 'r') as c:
    params = json.load(c)['params']
    local_server = True


app = Flask(__name__)
app.secret_key = 'secret123'
app.config['UPLOAD_FOLDER'] = os.path.join(app.root_path, params['upload_location'])
ckeditor = CKEditor(app)
app.config.update(
    MAIL_SERVER = 'smtp.gmail.com',
    MAIL_PORT = 465,
    MAIL_USE_SSL = True,
    MAIL_USERNAME = params["gmail_user"],
    MAIL_PASSWORD = params["gmail_password"]
)

mail = Mail(app)

if(local_server):
    app.config["SQLALCHEMY_DATABASE_URI"] = params['local_uri']
else:
    app.config['SQLALCHEMY_DATABASE_URI'] = params['prod_uri']


db = SQLAlchemy(app)

def markdown_to_html(text):
    if not text:
        return ""
    # Escape HTML to prevent XSS
    import html
    text = html.escape(text)
    
    # Bold: **bold**
    text = re.sub(r'\*\*(.*?)\*\*', r'<strong>\1</strong>', text)
    # Italics: *italics*
    text = re.sub(r'\*(.*?)\*', r'<em>\1</em>', text)
    # Links: [text](url)
    text = re.sub(r'\[(.*?)\]\((.*?)\)', r'<a href="\2" target="_blank">\1</a>', text)
    # Newlines to <br>
    text = text.replace('\n', '<br>')
    return text

app.jinja_env.filters['markdown'] = markdown_to_html

def is_valid_email(email):
    # Standard email regex
    pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
    return re.match(pattern, email) is not None

class Contacts(db.Model):
    s_no = db.Column(db.Integer, primary_key = True)
    first_name = db.Column(db.String(20), nullable = False)
    last_name = db.Column(db.String(10), nullable = False)
    email = db.Column(db.String(50), nullable = False)
    msg = db.Column(db.String(200), nullable = True)

class Newsletter(db.Model):
    s_no = db.Column(db.Integer, primary_key = True)
    email = db.Column(db.String(100), nullable = False, unique = True)
    date = db.Column(db.DateTime, default = datetime.now)

class Blogposte(db.Model):
    s_no = db.Column(db.Integer, primary_key = True)
    title = db.Column(db.String(100), nullable = False)
    blogby = db.Column(db.String(20), nullable = False)
    slug = db.Column(db.String(21))
    content = db.Column(db.Text, nullable = False)
    date = db.Column(db.DateTime, nullable = True)
    img = db.Column(db.String(255), nullable=True)
    tldr = db.Column(db.Text, nullable = True)

class Comments(db.Model):
    s_no = db.Column(db.Integer, primary_key = True)
    post_slug = db.Column(db.String(21), nullable = False)
    name = db.Column(db.String(100), nullable = False)
    email = db.Column(db.String(100), nullable = False)
    website = db.Column(db.String(200), nullable = True)
    message = db.Column(db.String(500), nullable = True)
    date = db.Column(db.DateTime, default = datetime.now)
    parent_id = db.Column(db.Integer, nullable = True)

class PostReaction(db.Model):
    s_no = db.Column(db.Integer, primary_key = True)
    post_slug = db.Column(db.String(21), nullable = False, unique = True)
    likes = db.Column(db.Integer, default = 0)
    loves = db.Column(db.Integer, default = 0)
    wows = db.Column(db.Integer, default = 0)
    thanks = db.Column(db.Integer, default = 0)


@app.route('/search')
def search():
    query = request.args.get('q')
    if query:
        posts = Blogposte.query.filter(Blogposte.title.contains(query) | Blogposte.content.contains(query)).all()
    else:
        posts = []
    return render_template('index.html', params=params, posts=posts, prev="#", next="#", reactions=None)

@app.route('/')
def home():
    post = Blogposte.query.filter_by().all() #iski jagah hum "posts = Blogposte.query.limit(params['no_of_posts']).all()" bhi likh sakte hain"
    last = math.ceil(len(post)/int(params['no_of_posts']))

    # Pagination Logic
    page = request.args.get('page')
    if(page and str(page).isnumeric()):
        page = int(page)
    else:
        page = 1
    
    post = post[(page-1)*int(params['no_of_posts']): (page-1)*int(params['no_of_posts']) + int(params['no_of_posts'])]
    
    if(page == 1):
        prev = "#"
        next = "/?page=" + str(page + 1) + "#blog-section"
    elif(page == last):
        prev = "/?page=" + str(page - 1) + "#blog-section"
        next = "#"
    else:
        prev = "/?page=" + str(page - 1) + "#blog-section"
        next = "/?page=" + str(page + 1) + "#blog-section"
    return render_template('index.html', params=params, posts=post, prev=prev, next=next, reactions=None)

@app.route('/post/<string:post_slug>', methods =['GET'])
def post_rout(post_slug):
    try:
        post = Blogposte.query.filter_by(slug=post_slug).first()
        if post:
            try:
                # Log only a truncated, safe preview to avoid printing problematic characters
                preview = (post.content[:500] + '...') if post.content and len(post.content) > 500 else (post.content or '')
                app.logger.debug("DEBUG SINGLE VIEW CONTENT: %s", preview)
            except Exception:
                app.logger.debug("DEBUG SINGLE VIEW CONTENT: <unprintable content>")

        # Ensure reactions row exists
        reactions = PostReaction.query.filter_by(post_slug=post_slug).first()
        if not reactions:
            reactions = PostReaction(post_slug=post_slug)
            db.session.add(reactions)
            db.session.commit()

        # Fetch and organize comments
        all_comments = Comments.query.filter_by(post_slug=post_slug).order_by(Comments.date.asc()).all()
        comments_count = len(all_comments)

        # Group comments into parent-child relationship
        comments_tree = []
        comment_map = {c.s_no: {'data': c, 'replies': []} for c in all_comments}

        for c in all_comments:
            if c.parent_id and c.parent_id in comment_map:
                comment_map[c.parent_id]['replies'].append(comment_map[c.s_no])
            else:
                comments_tree.append(comment_map[c.s_no])

        # Fetch recommended posts (random 3 excluding current)
        # Use db.func.random() which is supported on SQLite/Postgres; fall back to rand()
        try:
            recommended_posts = Blogposte.query.filter(Blogposte.slug != post_slug).order_by(db.func.random()).limit(3).all()
        except Exception:
            recommended_posts = Blogposte.query.filter(Blogposte.slug != post_slug).order_by(db.func.rand()).limit(3).all()

        return render_template('single.html', params=params, post=post, comments=comments_tree, comments_count=comments_count, reactions=reactions, recommended_posts=recommended_posts)
    except OSError as oe:
        # Log OSError details to a diagnostic file for investigation
        with open('diag_error.txt', 'a', encoding='utf-8') as f:
            f.write(f"OSError in post_rout for slug={post_slug}: {oe!r}\n")
            traceback.print_exc(file=f)
        # Return a user-friendly 400 page
        return render_template('index.html', params=params, posts=[], prev="#", next="#", reactions=None), 400
    except Exception as e:
        # Log unexpected exceptions too
        with open('diag_error.txt', 'a', encoding='utf-8') as f:
            f.write(f"Exception in post_rout for slug={post_slug}: {e!r}\n")
            traceback.print_exc(file=f)
        return render_template('index.html', params=params, posts=[], prev="#", next="#", reactions=None), 500

@app.route('/react', methods=['POST'])
def react():
    data = request.get_json()
    post_slug = data.get('post_slug')
    reaction_type = data.get('type') # 'likes', 'loves', 'wows', 'thanks'
    
    if not post_slug or not reaction_type:
        return json.dumps({'error': 'Invalid data'}), 400, {'ContentType':'application/json'}
        
    reactions = PostReaction.query.filter_by(post_slug=post_slug).first()
    if not reactions:
        reactions = PostReaction(post_slug=post_slug)
        db.session.add(reactions)
    
    if reaction_type == 'likes': reactions.likes += 1
    elif reaction_type == 'loves': reactions.loves += 1
    elif reaction_type == 'wows': reactions.wows += 1
    elif reaction_type == 'thanks': reactions.thanks += 1
    
    db.session.commit()
    
    return json.dumps({
        'likes': reactions.likes,
        'loves': reactions.loves,
        'wows': reactions.wows,
        'thanks': reactions.thanks
    }), 200, {'ContentType':'application/json'}

@app.route('/add-comment', methods=['POST'])
def add_comment():
    post_slug = request.form.get('post_slug')
    name = request.form.get('name')
    email = request.form.get('email')
    website = request.form.get('website')
    message = request.form.get('message')
    parent_id = request.form.get('parent_id') # New field for threading
    
    if name and email and message and post_slug and is_valid_email(email):
        # Convert empty string parent_id to None
        p_id = int(parent_id) if parent_id and parent_id.strip() else None
        entry = Comments(post_slug=post_slug, name=name, email=email, website=website, message=message, parent_id=p_id)
        db.session.add(entry)
        db.session.commit()
    
    return redirect(request.referrer if request.referrer else '/')

@app.route('/about')
def about_alias():
    return render_template('about.html', params=params)

@app.route('/trips')
def trips():
    return render_template('trips.html')

@app.route('/blog')
def blog():
    posts = Blogposte.query.all()
    return render_template('blog.html', posts=posts, params=params, reactions=None)

@app.route('/contact', methods=['GET', 'POST'])
def contact():
    if request.method == 'POST':
        # ADDING ENTRIES FILL BY USERS TO DATABASE
        f_name = request.form.get('fst_name')
        l_name = request.form.get('lst_name')
        email = request.form.get('email')
        text_area = request.form.get('msg')

        if not is_valid_email(email):
             return render_template('contact.html', error="please enter a valid mail")

        entry = Contacts(first_name=f_name, last_name=l_name, email=email, msg=text_area)
        db.session.add(entry)
        db.session.commit()
        
        mail.send_message('New message from' + f_name + ' ' + l_name, 
                          sender=email,
                          recipients=[params['gmail_user']],
                                      body = text_area + "\n" + email)

    return render_template('contact.html')


@app.route('/subscribe', methods=['POST'])
def subscribe():
    email = request.form.get('email')
    
    if email and is_valid_email(email):
        # Check if email already exists
        existing = Newsletter.query.filter_by(email=email).first()
        if not existing:
            entry = Newsletter(email=email)
            db.session.add(entry)
            db.session.commit()
    
    # Redirect back to the page the user came from
    return redirect(request.referrer if request.referrer else '/')


@app.route('/about')
def about():
    return render_template('about.html', params=params)


@app.route('/trip-single/<string:article>')
@app.route('/trip-single')
def trip_single(article='technology'):
    
    # Define content for each article type
    articles_content = {
        'technology': {
            'title': 'Technology Trends',
            'category': 'Featured',
            'intro': 'Discover the latest innovations shaping our digital future and their impact on society.',
            'section_title': 'Get Started with Tech',
            'para1': 'Technology is evolving at an unprecedented pace, transforming how we live, work, and interact. From artificial intelligence and machine learning to blockchain and quantum computing, staying informed about tech trends is essential in today\'s digital age.',
            'para2': 'The most impactful technologies are those that solve real-world problems and improve human experiences. By understanding emerging trends, you can make informed decisions about adopting new tools and staying competitive in your field.',
            'para3': 'Explore the latest developments in cloud computing, cybersecurity, and digital transformation. Learn how organizations are leveraging technology to drive innovation and create value in an increasingly connected world.',
            'para4': 'Artificial intelligence and automation are reshaping industries. Discover how machine learning algorithms are being applied to solve complex challenges and unlock new opportunities across various sectors.',
            'para5': 'The future belongs to those who embrace technological change while maintaining ethical standards. Join our community of tech enthusiasts and thought leaders who are shaping tomorrow\'s digital landscape.'
        },
        'lifestyle': {
            'title': 'Personal Growth Guide',
            'category': 'Lifestyle',
            'intro': 'Transform your life through mindfulness, self-improvement, and meaningful habits.',
            'section_title': 'Begin Your Growth Journey',
            'para1': 'Personal growth is a continuous journey of self-discovery and improvement. It\'s about developing new skills, cultivating positive habits, and becoming the best version of yourself. This guide explores practical strategies for meaningful personal development.',
            'para2': 'The foundation of personal growth lies in self-awareness. Understanding your strengths, weaknesses, values, and aspirations allows you to set meaningful goals and take intentional steps toward achieving them.',
            'para3': 'Establish daily habits that support your growth. Whether through meditation, journaling, reading, or exercise, small consistent actions compound over time to create significant life changes.',
            'para4': 'Surround yourself with positive influences and supportive communities. Growth accelerates when you engage with mentors, peers, and resources that challenge and inspire you to reach higher.',
            'para5': 'Remember that personal growth is not linear. Embrace challenges as learning opportunities, celebrate progress, and maintain patience with yourself. Your growth story is unique and valuable.'
        },
        'business': {
            'title': 'Startup Success Tips',
            'category': 'Business',
            'intro': 'Essential strategies and insights for launching and scaling a successful startup.',
            'section_title': 'Launch Your Startup Journey',
            'para1': 'Starting a business requires vision, determination, and strategic planning. Whether you\'re a first-time entrepreneur or experienced founder, understanding key startup principles is crucial for success in today\'s competitive landscape.',
            'para2': 'Identify a genuine market need and develop a solution that resonates with your target audience. Conduct thorough market research, validate your assumptions, and refine your business model based on customer feedback.',
            'para3': 'Build a strong team with complementary skills and shared values. Your team is your greatest asset—invest in hiring talented individuals who are passionate about your mission and vision.',
            'para4': 'Focus on sustainable growth rather than rapid expansion. Develop a solid financial plan, manage cash flow carefully, and scale your operations strategically to maintain profitability.',
            'para5': 'Stay adaptable and embrace innovation. The startup landscape is dynamic; successful entrepreneurs remain flexible, learn from failures, and continuously evolve their strategies.'
        },
        'health': {
            'title': 'Wellness Essentials',
            'category': 'Health',
            'intro': 'Holistic approaches to physical health, mental wellbeing, and sustainable wellness practices.',
            'section_title': 'Start Your Wellness Journey',
            'para1': 'True wellness encompasses physical health, mental wellbeing, and emotional balance. This comprehensive guide explores practical strategies for creating a sustainable wellness lifestyle that supports your long-term health and happiness.',
            'para2': 'Physical activity is foundational to wellness. Regular exercise improves cardiovascular health, strengthens muscles, enhances mental clarity, and boosts overall energy levels. Find activities you enjoy and make movement a non-negotiable part of your routine.',
            'para3': 'Nutrition plays a vital role in your wellbeing. Nourish your body with whole, nutrient-dense foods. Focus on balance rather than restriction, and develop a healthy relationship with eating that supports both your physical and mental health.',
            'para4': 'Mental health is equally important as physical health. Practice stress management techniques such as meditation, breathing exercises, and mindfulness. Seek professional support when needed and prioritize quality sleep.',
            'para5': 'Create a personalized wellness plan that aligns with your lifestyle and goals. Remember that wellness is a journey, not a destination. Celebrate small victories and remain committed to continuous improvement.'
        },
        'travel': {
            'title': 'Exploring New Horizons',
            'category': 'Travel',
            'intro': 'Discover the art of travel writing and how to document your adventures with depth, authenticity, and engaging storytelling techniques.',
            'section_title': 'Begin Your Travel Adventure',
            'para1': 'Starting your journey into exploration and discovery has never been easier. Whether you\'re a seasoned traveler or planning your first adventure, this guide provides insights for meaningful travel experiences and authentic cultural connections.',
            'para2': 'The most memorable travel experiences come from stepping off the beaten path and engaging authentically with local communities. Approach each destination with curiosity, respect, and a willingness to learn from different cultures.',
            'para3': 'Plan strategically but stay flexible. Balance your itinerary with spontaneity, allowing room for unexpected discoveries and authentic interactions that often become the most cherished travel memories.',
            'para4': 'Document your journey thoughtfully through photography, journaling, or blogging. These practices help you process your experiences and share your adventures in ways that inspire and inform others.',
            'para5': 'Travel transforms us. Each journey broadens our perspectives, challenges our assumptions, and connects us to the global community. Approach your travels with an open heart and a commitment to meaningful exploration.'
        },
        'culture': {
            'title': 'Creative Expression',
            'category': 'Culture',
            'intro': 'Explore the power of creativity, artistic expression, and cultural appreciation in enriching human experience.',
            'section_title': 'Unlock Your Creative Potential',
            'para1': 'Creative expression is fundamental to human flourishing. Whether through art, music, writing, or other mediums, creativity allows us to communicate ideas, process emotions, and connect with others on a profound level.',
            'para2': 'Embrace your unique creative voice. Don\'t compare your journey to others; instead, focus on developing your authentic perspective and expression. Your creativity has value and deserves to be shared with the world.',
            'para3': 'Explore diverse cultural expressions to expand your understanding and appreciation. Different cultures offer unique perspectives, artistic traditions, and creative innovations that enrich our collective human experience.',
            'para4': 'Create a supportive environment for creativity. Dedicate time and space for creative pursuits, surround yourself with inspiring influences, and engage with communities that celebrate artistic expression.',
            'para5': 'Remember that creativity is not limited to artists. Everyone possesses creative potential. Cultivate curiosity, experiment fearlessly, and allow yourself to grow through the creative process.'
        }
    }
    
    content = articles_content.get(article, articles_content['technology'])
    return render_template('trip-single.html', content=content, params=params)

@app.route('/dashboard', methods=['GET', 'POST'])
def dashboard():

    # Fetch posts for the dashboard table
    posts = Blogposte.query.order_by(Blogposte.s_no.asc()).all()

    # If admin already logged in
    if 'user' in session and session['user'] == params['admin_user']:
        return render_template('dashboard.html', params=params, posts=posts)

    if request.method == 'POST':
        username = request.form.get('uname')
        userpass = request.form.get('pass')

        if (username == params['admin_user'] and 
            (userpass == params['admin_password'] or check_password_hash(params['admin_password'], userpass))):
            
            session['user'] = username
            return render_template('dashboard.html', params=params, posts=posts)

    # Otherwise show login page
    return render_template('login.html', params=params)

@app.errorhandler(404)
def page_not_found(e):
    return render_template('index.html', params=params, posts=[]), 404

@app.route('/edit/<int:s_no>', methods=['GET', 'POST'])
def edit(s_no):
    # Allow viewing the create-new-post form without login (GET /edit/0)
    if request.method == 'GET' and s_no == 0:
        return render_template('edit.html', params=params, post=None)

    # Allow creating a new post via POST even if not logged in
    if request.method == 'POST' and s_no == 0:
        box_title = request.form.get('title')
        blogby = request.form.get('blogby')
        slug = request.form.get('slug')
        content = request.form.get('content')
        date = datetime.now()

        # Handle Image Upload
        img_filename = 'default.jpg' # Default if no image
        if 'img_file' in request.files:
            file = request.files['img_file']
            if file and file.filename != '':
                filename = secure_filename(file.filename)
                file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                img_filename = filename

        post = Blogposte(title=box_title, blogby=blogby, slug=slug, content=content, img=img_filename, date=date)
        db.session.add(post)
        db.session.commit()
        # After creating a post, redirect to dashboard or home to see it
        return redirect('/dashboard')

    # For editing existing posts, require admin login
    if 'user' in session and session['user'] == params['admin_user']:
        if request.method == 'POST':
            box_title = request.form.get('title')
            blogby = request.form.get('blogby')
            slug = request.form.get('slug')
            content = request.form.get('content')
            img_file = request.form.get('img_file')
            date = datetime.now()

            post = Blogposte.query.filter_by(s_no=s_no).first()
            if post:
                post.title = box_title
                post.blogby = blogby
                post.slug = slug
                post.content = content
                
                # Update Image if new one uploaded
                if 'img_file' in request.files:
                    file = request.files['img_file']
                    if file and file.filename != '':
                        filename = secure_filename(file.filename)
                        file.save(os.path.join(app.config['UPLOAD_FOLDER'], filename))
                        post.img = filename
                
                post.date = date
                db.session.commit()
            return redirect(f'/edit/{s_no}')

        post = Blogposte.query.filter_by(s_no=s_no).first()
        return render_template('edit.html', params=params, post=post)

    return redirect('/dashboard')

@app.route('/uploader', methods=['GET', 'POST'])
def uploader():
    if('user' in session and session['user'] == params['admin_user']):
        if request.method == 'POST':
            f = request.files['file1']
            f.save(os.path.join(app.config['UPLOAD_FOLDER'], secure_filename(f.filename)))
            return "File Uploaded Successfully"

    return redirect('/dashboard')


@app.route('/logout')
def logout():
    session.pop('user')
    return redirect('/dashboard')

@app.route('/delete/<int:s_no>', methods=['GET', 'POST'])
def delete(s_no):
    if('user' in session and session['user'] == params['admin_user']):
        posts = Blogposte.query.filter_by(s_no=s_no).first()
        db.session.delete(posts)
        db.session.commit()
        return redirect('/dashboard')





if __name__ =='__main__':
    app.run(debug=True, port=8000)