---
layout: post
title:  "MicroCeph How To, 2"
description: "How to enable RGW with a TLS certificate on a single-node MicroCeph install (second draft)."
date:   2026-1-29 03:33:03 +0100
categories: docs
---

_This is the second draft of a how-to written in the context of the Canonical Open Documentation Academy (CODA)._

<div class="rst-doc" id="how-to-enable-rgw-with-a-tls-certificate">
<h2 class="title">How to enable RGW with a TLS certificate</h2>
<p>This guide will demonstrate how to enable RGW with a TLS certificate, in order to access a MicroCeph single node installation through a https endpoint.</p>
<section id="prerequisites">
<h3>Prerequisites</h3>
<ul class="simple">
<li><p><a class="reference external" href="https://canonical-microceph.readthedocs-hosted.com/latest/tutorial/get-started/">a MicroCeph single node installation</a>. This will have RGW enabled.</p></li>
<li><p><a class="reference external" href="https://www.digitalocean.com/community/tutorials/openssl-essentials-working-with-ssl-certificates-private-keys-and-csrs">a valid TLS certificate</a>. We will use Certbot to obtain a TLS certificate from Let's Encrypt. You can also use a self-signed certificate, or request one from an external/commercial CA.</p></li>
</ul>
</section>
<section id="get-a-tls-certificate-with-certbot">
<h3>Get a TLS certificate with Certbot</h3>
<p>Certbot is a command line utility which makes acquiring and renewing SSL certificates from LetsEncrypt an easy, free and automated process. You can install Certbot with the snap or apt package manager.</p>
<section id="install-certbot">
<h4>Install Certbot</h4>
<p>To install Certbot with snap:</p>
<p><span class="docutils literal">sudo snap install certbot <span class="pre">--classic</span></span></p>
<p>Or apt:</p>
<p><span class="docutils literal">sudo <span class="pre">apt-get</span> install certbot <span class="pre">python3-certbot-apache</span> <span class="pre">-y</span></span></p>
</section>
<section id="get-a-certificate">
<h4>Get a certificate</h4>
<p>In the following command, replace the placeholders with your domain and valid email address (for certificate renewals).</p>
<pre class="code literal-block"><code>sudo certbot certonly --manual \
    --preferred-challenges dns \
    -d s3.yourdomain.com \
    -m your-email&#64;example.com \
    --agree-tos</code></pre>
<p>You will be asked to set a DNS record in order to verify ownership of your domain.</p>
<pre class="code literal-block"><code>Please deploy a DNS TXT record under the name:

_acme-challenge.s3.yourdomain.com.

with the following value:

MKc2mNJmrOuZ5-6zcxnD3NUCb_0w_mRG8bOPIA8K66w</code></pre>
<p>Your certificate should be automatically issued and downloaded.</p>
</section>
</section>
<section id="disable-rgw">
<h3>Disable RGW</h3>
<p>If you try enabling RGW when it is already enabled, you will get the following error:</p>
<pre class="code literal-block"><code>Error: failed placing service rgw: host failed hospitality checks
for rgw enablement: rgw service already active on host`</code></pre>
<p>So, if you followed the above guide to set up your MicroCeph node, you first need to run:</p>
<pre class="code literal-block"><code>sudo microceph disable rgw</code></pre>
</section>
<section id="enable-rgw-with-your-certificate">
<h3>Enable RGW with your certificate</h3>
<p>The <span class="docutils literal">enable</span> command expects the actual base 64 certificate and key, not just the file path. This can be done with the following command, where you will need to substitute the actual path to your certificate and key.</p>
<pre class="code literal-block"><code>sudo microceph enable rgw \
--ssl-certificate &quot;$(base64 -w0 ./domain.crt)&quot; \
--ssl-private-key &quot;$(base64 -w0 ./domain.key)&quot;</code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If you used Let's Encrypt to obtain your certificate, the paths should look like <span class="docutils literal">/etc/letsencrypt/live/s3.yourdomain.com/fullchain.pem</span> for the certificate and <span class="docutils literal">/etc/letsencrypt/live/s3.yourdomain.com/privkey.pem</span> for the key.</p>
</aside>
<p>If your port 443 is already in use, you can specify a different SSL port:</p>
<pre class="code literal-block"><code>sudo microceph enable rgw \
--ssl-port 7443 \
--ssl-certificate &quot;$(base64 -w0 ./domain.crt)&quot; \
--ssl-private-key &quot;$(base64 -w0 ./domain.key)&quot;</code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If you use a different port number, you will need to include it when accessing your endpoint: in this example, connect to <span class="docutils literal"><span class="pre">https://s3.yourdomain.com:7443</span></span></p>
</aside>
</section>
<section id="verify-the-configuration">
<h3>Verify the configuration</h3>
<p>You can check your configuration with the following command: <span class="docutils literal">cat /var/snap/microceph/current/conf/radosgw.conf</span></p>
<p>The output should be similar to this, with your own IP address and port number:</p>
<pre class="code literal-block"><code># Generated by MicroCeph, DO NOT EDIT.
[global]
mon host = [IP ADDRESS]
run dir = /var/snap/microceph/1601/run
auth allow insecure global id reclaim = false

[client.radosgw.gateway]
rgw init timeout = 1200
rgw frontends = beast ssl_port=7443 ssl_certificate=/var/snap/
microceph/    common/server.crt ssl_private_key=/var/snap/microceph/
common/server.key</code></pre>
</section>
<section id="connect-to-your-endpoint">
<h3>Connect to your endpoint</h3>
<p>You can now use your chosen domain name to access your S3 endpoint through https.</p>
<pre class="code console literal-block"><code><span class="gp">$ </span>curl<span class="w"> </span>https://s3.yourdomain.com:7443<span class="w">
</span><span class="go">
&lt;?xml version=&quot;1.0&quot; encoding=&quot;UTF-8&quot;?&gt;&lt;ListAllMyBucketsResult
xmlns=&quot;http://s3.amazonaws.com/doc/2006-03-01/&quot;&gt;&lt;Owner&gt;&lt;ID&gt;anonymous&lt;/
ID&gt;&lt;/Owner&gt;&lt;Buckets&gt;&lt;/Buckets&gt;&lt;/ListAllMyBucketsResult&gt;#</span></code></pre>
<aside class="admonition note">
<p class="admonition-title">Note</p>
<p>If your certificate is self-signed, you may get a browser warning. This is okay to bypass, but we recommend using Certbot.</p>
</aside>
</section>
</div>
