import { env } from '$env/dynamic/private';
import { LOGO_ICON_ASSET, SITE_URL } from '$lib/constants/urls';
import { t, type SupportedLocale } from '$lib/i18n';
import nodemailer from 'nodemailer';

const LOGO_URL = `${SITE_URL}${LOGO_ICON_ASSET}`;

function escapeHtml(raw: string): string {
	return raw
		.replaceAll('&', '&amp;')
		.replaceAll('<', '&lt;')
		.replaceAll('>', '&gt;')
		.replaceAll('"', '&quot;')
		.replaceAll("'", '&#39;');
}

export interface RenderedOtpEmail {
	subject: string;
	text: string;
	html: string;
}

export function renderOtpEmail(locale: SupportedLocale, code: string): RenderedOtpEmail {
	const subject = t(locale, 'otpEmailSubject', { code });
	const heading = t(locale, 'otpEmailHeading');
	const intro = t(locale, 'otpEmailIntro');
	const expiry = t(locale, 'otpEmailExpiry');
	const footer = t(locale, 'otpEmailFooter');
	const madeIn = t(locale, 'otpEmailMadeIn');

	const text = `${heading}\n\n${intro}\n\n${code}\n\n${expiry}\n\n— ${footer}\n${madeIn}\n${SITE_URL}`;

	const html = `<!doctype html>
<html lang="${escapeHtml(locale)}">
  <head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>${escapeHtml(subject)}</title>
  </head>
  <body style="margin:0;padding:0;background-color:transparent;color:#f5f5f5;font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,Helvetica,Arial,sans-serif;">
    <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="background-color:transparent;padding:24px 16px;">
      <tr>
        <td align="center">
          <table role="presentation" width="100%" cellspacing="0" cellpadding="0" style="max-width:480px;background-color:#1e1e1e;border:1px solid #333333;border-radius:16px;padding:32px 24px;">
            <tr>
              <td style="font-size:20px;font-weight:700;color:#10b981;padding-bottom:16px;text-align:center;">
                MovieScout
              </td>
            </tr>
            <tr>
              <td style="font-size:18px;font-weight:700;color:#f5f5f5;padding-bottom:12px;text-align:center;">
                ${escapeHtml(heading)}
              </td>
            </tr>
            <tr>
              <td style="font-size:14px;line-height:1.5;color:#9e9e9e;padding-bottom:24px;text-align:center;">
                ${escapeHtml(intro)}
              </td>
            </tr>
            <tr>
              <td align="center" style="padding-bottom:24px;">
                <div style="display:inline-block;background-color:#2b2b2b;border:1px solid #404040;border-radius:12px;padding:16px 28px;font-size:28px;font-weight:700;letter-spacing:8px;color:#f5f5f5;font-variant-numeric:tabular-nums;">
                  ${escapeHtml(code)}
                </div>
              </td>
            </tr>
            <tr>
              <td style="font-size:12px;line-height:1.5;color:#9e9e9e;padding-bottom:24px;text-align:center;">
                ${escapeHtml(expiry)}
              </td>
            </tr>
            <tr>
              <td align="center" style="border-top:1px solid #333333;padding-top:20px;">
                <a href="${SITE_URL}" style="text-decoration:none;display:inline-block;margin-bottom:8px;">
                  <img src="${LOGO_URL}" alt="MovieScout" width="28" height="28" style="display:block;border:0;border-radius:6px;margin:0 auto;" />
                </a>
                <div style="font-size:13px;font-weight:600;color:#f5f5f5;line-height:1.4;">
                  ${escapeHtml(footer)}
                </div>
                <div style="font-size:12px;color:#8e8e8e;line-height:1.4;margin-top:2px;">
                  ${escapeHtml(madeIn)}
                </div>
              </td>
            </tr>
          </table>
        </td>
      </tr>
    </table>
  </body>
</html>`;

	return { subject, text, html };
}

export function isEmailProviderConfigured(): boolean {
	const host = env.SMTP_HOST?.trim();
	const rawPort = env.SMTP_PORT?.trim() || '465';
	const port = Number.parseInt(rawPort, 10);
	const user = env.SMTP_USER?.trim();
	const pass = env.SMTP_PASS?.trim();
	const from = env.AUTH_EMAIL_FROM?.trim();
	return Boolean(host && Number.isFinite(port) && port > 0 && user && pass && from);
}

export async function sendAuthEmail({
	to,
	email
}: {
	to: string;
	email: RenderedOtpEmail;
}): Promise<void> {
	const host = env.SMTP_HOST?.trim();
	const rawPort = env.SMTP_PORT?.trim() || '465';
	const port = Number.parseInt(rawPort, 10);
	const user = env.SMTP_USER?.trim();
	const pass = env.SMTP_PASS?.trim();
	const from = env.AUTH_EMAIL_FROM?.trim();

	if (!host || !Number.isFinite(port) || port <= 0 || !user || !pass || !from) {
		throw new Error('EMAIL_PROVIDER_NOT_CONFIGURED');
	}

	const transporter = nodemailer.createTransport({
		host,
		port,
		secure: port === 465,
		auth: { user, pass }
	});

	await transporter.sendMail({
		from,
		to,
		subject: email.subject,
		text: email.text,
		html: email.html
	});
}
